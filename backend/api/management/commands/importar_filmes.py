from django.core.management.base import BaseCommand, CommandError

from api import importador
from api.models import Filme


class Command(BaseCommand):
    help = 'Importa os filmes do JSON de referência para o banco de dados SQLite.'

    def add_arguments(self, parser):
        parser.add_argument(
            '--online',
            action='store_true',
            help='Baixa o JSON direto do GitHub em vez de usar a cópia local (api/data/filmes.json).',
        )

    def handle(self, *args, **opcoes):
        url = importador.URL_FILMES if opcoes['online'] else None
        origem = url or str(importador.ARQUIVO_LOCAL)
        self.stdout.write(f'Lendo filmes de: {origem}')
        try:
            dados = importador.carregar_json(url)
        except Exception as erro:  # rede indisponível, JSON inválido etc.
            raise CommandError(f'Não foi possível ler o JSON: {erro}') from erro

        criados, atualizados, removidos = importador.importar(Filme, dados)
        self.stdout.write(self.style.SUCCESS(
            f'Importação concluída: {criados} criado(s), {atualizados} atualizado(s), '
            f'{removidos} removido(s). '
            f'Total no banco: {Filme.objects.count()}.'
        ))
