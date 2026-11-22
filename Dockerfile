FROM node:22-bookworm-slim AS frontend-build
WORKDIR /build
COPY hardware-checkout/frontend/package.json hardware-checkout/frontend/package-lock.json ./
RUN npm ci --include=dev
COPY hardware-checkout/frontend/ ./
RUN npm run build

FROM python:3.12-slim-bookworm
ENV PYTHONUNBUFFERED=1
WORKDIR /app
COPY hardware-checkout/backend/requirements.txt ./backend/requirements.txt
RUN python -m pip install --no-cache-dir -r backend/requirements.txt
COPY hardware-checkout/backend/ ./backend/
COPY --from=frontend-build /build/dist/ ./frontend/dist/

WORKDIR /app/backend
CMD ["sh", "-c", "exec python -m uvicorn main:app --host 0.0.0.0 --port ${PORT:-10000}"]
