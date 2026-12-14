FROM python:3.13-slim
 
WORKDIR /app
 
# Install available OS security patches (fixes openssl, libc6, libzstd findings)
RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*
 
# Install dependencies first so Docker can cache this layer
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade setuptools \
    && pip install --no-cache-dir -r requirements.txt
 
COPY . .
 
# Run as a non-root user (a common scanner finding if left out)
RUN useradd --create-home appuser
USER appuser
 
# Gradio must listen on all interfaces inside a container
ENV GRADIO_SERVER_NAME=0.0.0.0
ENV GRADIO_SERVER_PORT=7860
EXPOSE 7860
 
# Lets Docker report whether the app is actually responding
HEALTHCHECK --interval=30s --timeout=5s --start-period=90s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:7860', timeout=3)"
 
# Start the Gradio app
CMD ["python", "app.py"]
