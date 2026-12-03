from django.contrib.auth.models import User
from django.core.management import call_command
from rest_framework import status
from rest_framework.test import APITestCase

from .models import Filme

CADASTRO_URL = '/api/usuarios/cadastro/'
TOKEN_URL = '/api/token/'
FILMES_URL = '/api/filmes/'


class CadastroTests(APITestCase):
    def dados(self, **extra):
        base = {
            'username': 'maria',
            'email': 'maria@exemplo.com',
            'password': 'SenhaForte#2026',
            'password2': 'SenhaForte#2026',
        }
        base.update(extra)
        return base

    def test_cadastro_com_sucesso(self):
        resposta = self.client.post(CADASTRO_URL, self.dados(), format='json')
        self.assertEqual(resposta.status_code, status.HTTP_201_CREATED)
        usuario = User.objects.get(username='maria')
        self.assertTrue(usuario.check_password('SenhaForte#2026'))  # senha gravada com hash
        self.assertNotIn('password', resposta.data['usuario'])

    def test_senhas_diferentes(self):
        resposta = self.client.post(CADASTRO_URL, self.dados(password2='Outra#2026'), format='json')
        self.assertEqual(resposta.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('password2', resposta.data)

    def test_senha_fraca(self):
        resposta = self.client.post(CADASTRO_URL, self.dados(password='123', password2='123'), format='json')
        self.assertEqual(resposta.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('password', resposta.data)

    def test_usuario_duplicado(self):
        self.client.post(CADASTRO_URL, self.dados(), format='json')
        resposta = self.client.post(CADASTRO_URL, self.dados(email='outro@exemplo.com'), format='json')
        self.assertEqual(resposta.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('username', resposta.data)


class TokenEFilmesTests(APITestCase):
    def setUp(self):
        User.objects.create_user('joao', 'joao@exemplo.com', 'SenhaForte#2026')
        call_command('importar_filmes', verbosity=0)

    def test_importacao_dos_filmes(self):
        self.assertEqual(Filme.objects.count(), 10)
        filme = Filme.objects.get(titulo='A Ilha do Medo')
        self.assertEqual(filme.ano, 2010)
        self.assertEqual(filme.duracao, '2h 18min')

    def test_importacao_nao_duplica(self):
        call_command('importar_filmes', verbosity=0)
        self.assertEqual(Filme.objects.count(), 10)

    def test_importacao_remove_filmes_fora_da_lista(self):
        Filme.objects.create(titulo='Filme Antigo', imagem='https://exemplo.com/p.jpg',
                             duracao='1h', ano=2000, nota=3)
        call_command('importar_filmes', verbosity=0)
        self.assertFalse(Filme.objects.filter(titulo='Filme Antigo').exists())
        self.assertEqual(Filme.objects.count(), 10)

    def test_login_retorna_jwt(self):
        resposta = self.client.post(TOKEN_URL, {'username': 'joao', 'password': 'SenhaForte#2026'}, format='json')
        self.assertEqual(resposta.status_code, status.HTTP_200_OK)
        self.assertIn('access', resposta.data)
        self.assertIn('refresh', resposta.data)

    def test_login_invalido(self):
        resposta = self.client.post(TOKEN_URL, {'username': 'joao', 'password': 'errada'}, format='json')
        self.assertEqual(resposta.status_code, status.HTTP_401_UNAUTHORIZED)

    def test_filmes_sem_token_e_bloqueado(self):
        resposta = self.client.get(FILMES_URL)
        self.assertEqual(resposta.status_code, status.HTTP_401_UNAUTHORIZED)

    def test_filmes_com_token(self):
        token = self.client.post(
            TOKEN_URL, {'username': 'joao', 'password': 'SenhaForte#2026'}, format='json'
        ).data['access']
        self.client.credentials(HTTP_AUTHORIZATION=f'Bearer {token}')
        resposta = self.client.get(FILMES_URL)
        self.assertEqual(resposta.status_code, status.HTTP_200_OK)
        self.assertEqual(len(resposta.data), 10)
        self.assertEqual(
            set(resposta.data[0].keys()), {'id', 'titulo', 'imagem', 'duracao', 'ano', 'nota'}
        )
