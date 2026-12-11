FROM python:3.12-slim

# Evita archivos .pyc y fuerza salida inmediata en logs de Docker
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# Instala el cliente de PostgreSQL (psql) para ejecutar scripts SQL y dependencias del sistema
RUN apt-get update && apt-get install -y --no-install-recommends \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Instala dependencias de Python
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copia el código fuente y carpetas del proyecto
COPY . .

# Comando por defecto al levantar el contenedor runner
CMD ["python", "ejecutar_todo.py"]