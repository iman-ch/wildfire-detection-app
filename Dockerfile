FROM python:3.13-slim

WORKDIR /app

# Install dependencies first so Docker can cache this layer
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# Run as a non-root user (a common scanner finding if left out)
RUN useradd --create-home appuser
USER appuser

# Gradio must listen on all interfaces inside a container
ENV GRADIO_SERVER_NAME=0.0.0.0
ENV GRADIO_SERVER_PORT=7860
EXPOSE 7860

# Change app.py to the name of your Gradio entry file
CMD ["python", "app.py"]
