from django.http import request
from django.shortcuts import render
from rest_framework.views import APIView, Response
from rest_framework import status
from filas.models import Unidade
from django.contrib.gis.geos import Point
from django.contrib.gis.db.models.functions import Distance
from .serializers import UnidadesSerializer, UnidadeDetailSerializer


class UnidadesView(APIView):
    def get(self, request):
       try:
           lat = request.query_params.get('lat')
           lon = request.query_params.get('lon')
       except (ValueError, TypeError):
           return Response({"error": "Invalid latitude or longitude"}, status=status.HTTP_400_BAD_REQUEST)

       limit = int(request.query_params.get('limit', 20))
       cursor = request.query_params.get('cursor')
       nome = request.query_params.get('nome')

       user_location = Point(float(lon), float(lat), srid=4326) if lat and lon else None

       if user_location:
            qs = Unidade.objects.annotate(
            distancia=Distance('localizacao', user_location)
            ).order_by('distancia', 'id')
       else:
           qs = Unidade.objects.all().order_by('id')

       if nome:
           qs = qs.filter(nome__icontains=nome)

       if cursor:
           try: 
                last_distancia, last_id = cursor.split('_')
                last_distancia = float(last_distancia)
                last_id = int(last_id)
                qs = qs.extra(
                    where=["""
                        (ST_Distance(localizacao, ST_GeogFromText(%s)) > %s)
                        OR
                        (ST_Distance(localizacao, ST_GeogFromText(%s)) = %s AND id > %s)
                    """],
                    params=[
                        f'SRID=4326;POINT({lon} {lat})', last_distancia,
                        f'SRID=4326;POINT({lon} {lat})', last_distancia, last_id
                    ]
                )
           except (ValueError, TypeError):
                return Response({"error": "Invalid cursor format"}, status=status.HTTP_400_BAD_REQUEST)
       unidades = list(qs[:limit + 1])

       has_more = len(unidades) > limit
       if has_more:
           unidades = unidades[:limit]
       next_cursor = None

       if has_more and unidades:
           last = unidades[-1]
           next_cursor = f"{last.localizacao}_{last.id}" 

       serializer = UnidadesSerializer(unidades, many=True, context={'request': request})

       return Response({
            "unidades": serializer.data,
            "has_more": has_more,
            "next_cursor": next_cursor
        })


class UnidadeDetailView(APIView):
    def get(self, request, pk):
        try:
            unidade = Unidade.objects.get(pk=pk)
        except Unidade.DoesNotExist:
            return Response({"error": "Unidade not found"}, status=status.HTTP_404_NOT_FOUND)

        serializer = UnidadeDetailSerializer(unidade)
        return Response(serializer.data)