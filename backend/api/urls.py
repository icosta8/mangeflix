from django.urls import path
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView

from .views import CadastroView, FilmeListView

urlpatterns = [
    path('usuarios/cadastro/', CadastroView.as_view(), name='cadastro'),
    path('token/', TokenObtainPairView.as_view(), name='token'),
    path('token/refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    path('filmes/', FilmeListView.as_view(), name='filmes'),
]
