from django.contrib.gis.db import models
import uuid

# Create your models here.

class Unidade(models.Model):
    nome = models.CharField(max_length=100, null=False)
    last_update = models.TimeField(null=True)
    localizacao = models.PointField(srid=4326, geography=True, null=True, blank=True)
    codigo_externo = models.UUIDField(
        default=uuid.uuid4,
        editable=False,
        unique=True,
        db_index=True,
    )
    logradouro = models.CharField(max_length=255, null=False)
    numero = models.CharField(max_length=20, null=False)
    bairro = models.CharField(max_length=100, null=False)
    cidade = models.CharField(max_length=100, null=False)
    estado = models.CharField(max_length=2, null=False)

    def __str__(self):
        return self.nome

class Servico(models.Model):
    nome = models.CharField(max_length=100)
    unidade = models.ForeignKey(Unidade, on_delete=models.CASCADE, related_name='servicos')
    ativo = models.BooleanField(default=True) 

    class Meta:
        unique_together = ('nome', 'unidade') 
        indexes = [models.Index(fields=['unidade', 'nome'])]

    def __str__(self):
        return f"{self.nome} ({self.unidade})"

class FilaStatus(models.Model):
    servico = models.ForeignKey(Servico, on_delete=models.CASCADE, related_name='historico')
    convencional_qtd = models.PositiveIntegerField(default=0)
    prioritario_qtd = models.PositiveIntegerField(default=0, blank=True) 
    tempo_espera_medio = models.IntegerField() 
    fluxo = models.IntegerField()  
    timestamp = models.DateTimeField(auto_now_add=True, db_index=True)

    class Meta:
        indexes = [models.Index(fields=['servico', 'timestamp'])] 
        ordering = ['-timestamp']

    def __str__(self):
        return f"{self.servico} - {self.timestamp.strftime('%Y-%m-%d %H:%M')}"