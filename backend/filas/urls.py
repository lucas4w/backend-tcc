from django.urls import path
from .views import UnidadesView, UnidadeDetailView

urlpatterns = [
    path('unidades/', UnidadesView.as_view(), name='unidades'),
    path('unidades/<int:pk>/', UnidadeDetailView.as_view(), name='unidade-detail')
]