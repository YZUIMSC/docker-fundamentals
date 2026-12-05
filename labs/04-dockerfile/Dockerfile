FROM python:3.12-alpine
ARG APP_VERSION=v1
ENV APP_VERSION=${APP_VERSION} PYTHONUNBUFFERED=1
WORKDIR /app
COPY app.py .
RUN mkdir -p /data && touch /data/.seed && chown -R 10001:10001 /data
USER 10001:10001
EXPOSE 8000
CMD ["python", "app.py"]
