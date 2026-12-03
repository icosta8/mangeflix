"""Leitura do JSON de filmes de referência e gravação no banco de dados.

Fonte oficial:
https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json

As chaves do JSON usam acentos ("duração", "ano de lançamento"), então elas são
localizadas pelo prefixo para não depender da codificação dos caracteres.
"""

import json
import urllib.request
from decimal import Decimal
from pathlib import Path

URL_FILMES = 'https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json'
ARQUIVO_LOCAL = Path(__file__).resolve().parent / 'data' / 'filmes.json'


def _valor(item, prefixo):
    for chave, valor in item.items():
        if chave.lower().startswith(prefixo):
            return valor
    raise KeyError(f'Campo iniciado por "{prefixo}" não encontrado em {item}')


def carregar_json(url=None):
    """Retorna a lista de filmes do arquivo local ou, se informado, da URL."""
    if url:
        with urllib.request.urlopen(url, timeout=15) as resposta:
            return json.loads(resposta.read().decode('utf-8'))
    return json.loads(ARQUIVO_LOCAL.read_text(encoding='utf-8'))


def converter(item):
    """Converte um item do JSON para os campos do model Filme."""
    return {
        'titulo': _valor(item, 'nome').strip(),
        'imagem': _valor(item, 'imagem').strip(),
        'duracao': _valor(item, 'dura').strip(),
        'ano': int(_valor(item, 'ano')),
        'nota': Decimal(str(_valor(item, 'nota')).replace(',', '.')),
    }


def importar(modelo_filme, dados):
    """Sincroniza o banco com o JSON: cria ou atualiza os filmes da lista e
    remove os que não estão mais nela. Retorna (criados, atualizados, removidos)."""
    criados = atualizados = 0
    titulos = []
    for item in dados:
        campos = converter(item)
        titulo = campos.pop('titulo')
        titulos.append(titulo)
        _, criado = modelo_filme.objects.update_or_create(titulo=titulo, defaults=campos)
        if criado:
            criados += 1
        else:
            atualizados += 1
    removidos, _ = modelo_filme.objects.exclude(titulo__in=titulos).delete()
    return criados, atualizados, removidos
