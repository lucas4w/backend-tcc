from rest_framework import serializers
from filas.models import Unidade
from django.contrib.gis.geos import Point


class UnidadesSerializer(serializers.ModelSerializer):
    distancia = serializers.SerializerMethodField()
    qtd_servicos_ativos = serializers.SerializerMethodField()

    class Meta:
        model = Unidade
        fields = ['id', 'nome', 'distancia', 'qtd_servicos_ativos', 'bairro']

    def get_distancia(self, obj):
        if hasattr(obj, 'distancia') and obj.distancia is not None:
            return obj.distancia.km
        return None

    def get_qtd_servicos_ativos(self, obj):
        return obj.servicos.filter(ativo=True).count()

class UnidadeDetailSerializer(serializers.ModelSerializer):
    class Meta:
        model = Unidade
        fields = ['id', 'nome', 'logradouro', 'numero', 'bairro', 'cidade', 'estado']