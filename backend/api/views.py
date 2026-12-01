from rest_framework import generics, status
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response

from .models import Filme
from .serializers import CadastroSerializer, FilmeSerializer


class CadastroView(generics.CreateAPIView):
    """POST /api/usuarios/cadastro/ — cria um novo usuário (rota pública)."""

    serializer_class = CadastroSerializer
    permission_classes = [AllowAny]

    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        usuario = serializer.save()
        return Response(
            {
                'mensagem': 'Usuário cadastrado com sucesso.',
                'usuario': {'id': usuario.id, 'username': usuario.username, 'email': usuario.email},
            },
            status=status.HTTP_201_CREATED,
        )


class FilmeListView(generics.ListAPIView):
    """GET /api/filmes/ — lista os filmes (exige token JWT)."""

    queryset = Filme.objects.all()
    serializer_class = FilmeSerializer
    permission_classes = [IsAuthenticated]
