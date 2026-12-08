FROM python:3.13-alpine AS build
WORKDIR /build
RUN apk add --no-cache build-base
RUN python -m venv /venv
ENV PATH="/venv/bin:$PATH"
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip \
 && pip install --no-cache-dir -r requirements.txt

FROM python:3.13-alpine
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/venv/bin:$PATH"
RUN apk upgrade --no-cache \
 && python -m pip uninstall -y pip \
 && find / -xdev -path "*python3*" -iname "setuptools*" -exec rm -rf {} + \
 && addgroup -S app \
 && adduser -S -G app -H -s /sbin/nologin appuser
WORKDIR /app
COPY --from=build /venv /venv
COPY --chown=root:root main.py .
USER appuser
EXPOSE 4000
HEALTHCHECK --interval=30s --timeout=3s \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:4000/')" || exit 1
CMD ["python", "main.py"]
