from django.urls import path
from .views import UnidadesView, UnidadeDetailView, UnidadeFavoritosView

urlpatterns = [
    path('unidades/', UnidadesView.as_view(), name='unidades'),
    path('unidades/<int:pk>/', UnidadeDetailView.as_view(), name='unidade-detail'),
    path('unidades/favoritos/', UnidadeFavoritosView.as_view(), name='unidade-favoritos'),
]
