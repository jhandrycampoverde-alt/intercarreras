import json
from urllib import request as http
from urllib.error import HTTPError, URLError
from django.conf import settings
from django.shortcuts import render


def api(ruta, datos=None):
    cuerpo = json.dumps(datos).encode() if datos else None
    peticion = http.Request(settings.API_URL + ruta, cuerpo, {"Content-Type": "application/json"})
    with http.urlopen(peticion, timeout=10) as r:
        return json.load(r)


def inicio(request):
    ctx = {}
    try:
        if request.method == "POST":
            d = request.POST.dict()
            d.pop("csrfmiddlewaretoken", None)
            ruta = "/" + ("confirmar" if d.pop("accion") == "confirmar" else "inscripciones")
            try:
                ctx["mensaje"] = api(ruta, d)["mensaje"]
            except HTTPError as e:
                ctx["mensaje"] = json.load(e).get("mensaje", "Revisa los datos")
        for clave in ("carreras", "categorias", "nomina"):
            ctx[clave] = api("/" + clave)
    except URLError:
        ctx["mensaje"] = "No hay conexión con la API. Enciende Spring Boot en el puerto 8080."
    return render(request, "index.html", ctx)
