from django.http import request
from django.shortcuts import render
from rest_framework.views import APIView, Response
from rest_framework import status
from django.db.models import Q
from filas.models import Unidade
from django.contrib.gis.geos import Point
from django.contrib.gis.db.models.functions import Distance
from .serializers import UnidadesSerializer, UnidadeDetailSerializer


class UnidadesView(APIView):
    def get(self, request):
        lat = request.query_params.get('lat')
        lon = request.query_params.get('lon')
        limit = int(request.query_params.get('limit', 20))
        cursor = request.query_params.get('cursor')
        nome = request.query_params.get('nome')

        user_location = None
        if lat is not None and lon is not None:
            try:
                user_location = Point(float(lon), float(lat), srid=4326)
            except (ValueError, TypeError):
                return Response(
                    {"error": "Invalid latitude or longitude"},
                    status=status.HTTP_400_BAD_REQUEST
                )

        if user_location:
            qs = (
                Unidade.objects
                .annotate(distancia=Distance('localizacao', user_location))
                .order_by('distancia', 'id')
            )
        else:
            qs = Unidade.objects.all().order_by('id')

        if nome:
            qs = qs.filter(nome__icontains=nome)

        if cursor:
            try:
                if user_location:
                    last_distancia_str, last_id_str = cursor.split('_', 1)
                    last_distancia = float(last_distancia_str)
                    last_id = int(last_id_str)

                    qs = qs.filter(
                        Q(distancia__gt=last_distancia) |
                        Q(distancia=last_distancia, id__gt=last_id)
                    )
                else:
                    last_id = int(cursor)
                    qs = qs.filter(id__gt=last_id)
            except (ValueError, TypeError):
                return Response(
                    {"error": "Invalid cursor format"},
                    status=status.HTTP_400_BAD_REQUEST
                )

        unidades = list(qs[:limit + 1])
        has_more = len(unidades) > limit
        if has_more:
            unidades = unidades[:limit]

        next_cursor = None
        if has_more and unidades:
            last = unidades[-1]
            if user_location:
                next_cursor = f"{last.distancia.m}_{last.id}"
            else:
                next_cursor = str(last.id)

        serializer = UnidadesSerializer(
            unidades, many=True, context={'request': request}
        )
        return Response({
            "unidades": serializer.data,
            "has_more": has_more,
            "next_cursor": next_cursor,
        })


class UnidadeFavoritosView(APIView):
    def get(self,request):
        try:
            lat = request.query_params.get('lat')
            lon = request.query_params.get('lon')
        except (ValueError, TypeError):
            return Response({"error": "Invalid latitude or longitude"}, status=status.HTTP_400_BAD_REQUEST)

        ids = request.query_params.get('ids')
        user_location = Point(float(lon), float(lat), srid=4326) if lat and lon else None

        if not ids:
            return Response({"error": "No IDs provided"}, status=status.HTTP_400_BAD_REQUEST)

        id_list = [int(id_str) for id_str in ids.split(',') if id_str.isdigit()]
        if not id_list:
            return Response({"error": "No valid IDs provided"}, status=status.HTTP_400_BAD_REQUEST)

        if user_location:
            qs = Unidade.objects.filter(id__in=id_list).annotate(
                distancia=Distance('localizacao', user_location)
            ).order_by('distancia', 'id')
        else:
            qs = Unidade.objects.filter(id__in=id_list).order_by('id')

        serializer = UnidadesSerializer(qs, many=True, context={'request': request})
        return Response({"unidades": serializer.data})



class UnidadeDetailView(APIView):
    def get(self, request, pk):
        try:
            unidade = Unidade.objects.get(pk=pk)
        except Unidade.DoesNotExist:
            return Response({"error": "Unidade not found"}, status=status.HTTP_404_NOT_FOUND)

        serializer = UnidadeDetailSerializer(unidade)
        return Response(serializer.data)
