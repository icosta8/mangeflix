from django.db import models


class Filme(models.Model):
    """Filme disponível no catálogo da Mange Flix."""

    titulo = models.CharField('título', max_length=200, unique=True)
    imagem = models.URLField('pôster (URL)', max_length=500)
    duracao = models.CharField('duração', max_length=50)
    ano = models.PositiveIntegerField('ano de lançamento')
    nota = models.DecimalField('nota de avaliação', max_digits=3, decimal_places=1)

    class Meta:
        ordering = ['titulo']
        verbose_name = 'filme'
        verbose_name_plural = 'filmes'

    def __str__(self):
        return f'{self.titulo} ({self.ano})'
