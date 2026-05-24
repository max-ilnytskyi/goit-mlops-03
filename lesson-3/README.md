# Lesson 3: Containerized ML Inference with TorchScript

## Project Structure

```text
lesson-3/
├── inference.py
├── export_model.py
├── model.pt
├── Dockerfile.fat
├── Dockerfile.slim
├── install_dev_tools.sh
├── comparison.txt
└── README.md
```

## Requirements

- Python 3.9+
- pip
- Docker
- Docker Compose

## Install Development Tools

For Ubuntu/Debian-based Linux:

```bash
bash install_dev_tools.sh
```

For safe testing on macOS:

```bash
docker run --rm -it -v "$PWD:/work" ubuntu:22.04 bash
```

Inside the container:

```bash
cd /work
bash install_dev_tools.sh
```

## Export Model

```bash
python3 export_model.py
```

This creates:

```text
model.pt
```

## Run Inference Locally

```bash
python3 inference.py sample_cat.jpg
```

With custom model path:

```bash
python3 inference.py sample_cat.jpg --model-path model.pt
```

## Build and Run Fat Image

```bash
docker build -f Dockerfile.fat -t ml-inference-fat .
```

```bash
docker run --rm -v "$PWD:/data" ml-inference-fat /data/sample_cat.jpg
```

## Build and Run Slim Image

```bash
docker build -f Dockerfile.slim -t ml-inference-slim .
```

```bash
docker run --rm -v "$PWD:/data" ml-inference-slim /data/sample_cat.jpg
```

## Apple Silicon Notes

Default local build uses `arm64`:

```bash
docker build -f Dockerfile.fat -t ml-inference-fat .
docker build -f Dockerfile.slim -t ml-inference-slim .
```

Optional `amd64` build:

```bash
docker build --platform linux/amd64 -f Dockerfile.fat -t ml-inference-fat-amd64 .
docker build --platform linux/amd64 -f Dockerfile.slim -t ml-inference-slim-amd64 .
```

## Inspect Images

```bash
docker images ml-inference-fat
docker images ml-inference-slim
```

```bash
docker history ml-inference-fat
docker history ml-inference-slim
```
