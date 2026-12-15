FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORTAL_BIND_HOST=0.0.0.0 \
    PORTAL_PUBLIC_ORIGIN=http://127.0.0.1:8775

WORKDIR /app

COPY server.py ./
COPY web ./web

RUN mkdir -p /app/runtime

EXPOSE 8775

HEALTHCHECK --interval=10s --timeout=4s --start-period=5s --retries=6 \
  CMD python -c "import os,sys,urllib.request; h=os.environ.get('PORTAL_PUBLIC_ORIGIN','http://127.0.0.1:8775').split('//',1)[1].split('/',1)[0]; r=urllib.request.urlopen(urllib.request.Request('http://127.0.0.1:8775/api/health', headers={'Host':h}), timeout=3); sys.exit(0 if r.status==200 else 1)" || exit 1

CMD ["python", "server.py", "--host", "0.0.0.0", "--data-dir", "/app/runtime"]
