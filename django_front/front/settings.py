from pathlib import Path
BASE_DIR = Path(__file__).resolve().parent.parent
SECRET_KEY = "solo-para-desarrollo"
DEBUG = True
ROOT_URLCONF = "front.urls"
MIDDLEWARE = ["django.middleware.csrf.CsrfViewMiddleware"]
TEMPLATES = [{"BACKEND": "django.template.backends.django.DjangoTemplates",
              "DIRS": [BASE_DIR / "templates"]}]
DATABASES = {}  # Django no toca la BD: todo pasa por la API
API_URL = "http://localhost:8080/api"
