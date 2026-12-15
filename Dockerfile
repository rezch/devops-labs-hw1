FROM python:3.12-alpine

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .

ENV APP_PORT=5001
ENV MARKER=sitelab
ENV PYTHONDONTWRITEBYTECODE=1
ARG VERSION=dev
RUN echo "$VERSION" > /app/VERSION
EXPOSE 5001

CMD ["python", "app.py"]
