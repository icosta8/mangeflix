from django.contrib.auth.models import User
from django.contrib.auth.password_validation import validate_password
from django.core.exceptions import ValidationError as DjangoValidationError
from rest_framework import serializers

from .models import Filme


class FilmeSerializer(serializers.ModelSerializer):
    nota = serializers.FloatField()

    class Meta:
        model = Filme
        fields = ['id', 'titulo', 'imagem', 'duracao', 'ano', 'nota']


class CadastroSerializer(serializers.ModelSerializer):
    """Valida os dados de um novo usuário e grava a senha com hash."""

    email = serializers.EmailField(required=True)
    password = serializers.CharField(write_only=True, style={'input_type': 'password'})
    password2 = serializers.CharField(write_only=True, label='Confirmação de senha')

    class Meta:
        model = User
        fields = ['id', 'username', 'email', 'password', 'password2']

    def validate_email(self, valor):
        if User.objects.filter(email__iexact=valor).exists():
            raise serializers.ValidationError('Já existe um usuário com este e-mail.')
        return valor

    def validate(self, dados):
        if dados['password'] != dados['password2']:
            raise serializers.ValidationError({'password2': 'As senhas não conferem.'})
        usuario = User(username=dados['username'], email=dados['email'])
        try:
            validate_password(dados['password'], user=usuario)
        except DjangoValidationError as erro:
            raise serializers.ValidationError({'password': list(erro.messages)})
        return dados

    def create(self, dados):
        dados.pop('password2')
        return User.objects.create_user(**dados)
