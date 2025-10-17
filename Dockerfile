# first stage
FROM python:3.12-alpine AS builder

WORKDIR /opt/app

COPY requirements.txt .

RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# second stage
FROM python:3.12-alpine

# Устанавливаем wget для HEALTHCHECK
RUN apk add --no-cache wget

WORKDIR /opt/app

# Копируем зависимости
COPY --from=builder /install /usr/local
COPY app/ .

# Создаем пользователя
RUN addgroup -g 1001 appgroup && \
    adduser -D -u 1001 -G appgroup markw124

RUN chown -R markw124:appgroup /opt/app

USER markw124

# Переменные окружения
ENV PATH=/usr/local/bin:$PATH
ENV PORT=8000

# Build-args для меток
ARG LAB_LOGIN
ARG LAB_TOKEN
ENV LAB_LOGIN=$LAB_LOGIN
ENV LAB_TOKEN=$LAB_TOKEN

# HEALTHCHECK
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget --no-verbose --tries=1 --spider http://localhost:8000/health || exit 1

LABEL org.lab.login=$LAB_LOGIN
LABEL org.lab.token=$LAB_TOKEN

EXPOSE 8000

ENTRYPOINT ["python", "app.py"]