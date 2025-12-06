# Assignment 4: Computer Vision Pipeline with YOLO, MLflow, and OpenVINO

## Overview

This project implements a complete computer vision pipeline integrating:
- **YOLO (YOLOv8)**: Object detection and model training
- **MLflow**: Experiment tracking, metrics logging, and model registry
- **OpenVINO**: Model optimization for efficient inference

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Docker Compose                       │
├──────────────────────┬──────────────────────────────────┤
│   Jupyter Container  │     MLflow Server Container      │
│   (test-model)       │     (mlflow)                     │
│   Port: 8889         │     Port: 5000                   │
│                      │                                  │
│   - YOLO Training    │     - Experiment Tracking        │
│   - OpenVINO Export  │     - Metrics Logging            │
│   - Inference        │     - Artifact Storage           │
└──────────────────────┴──────────────────────────────────┘
```

## Project Structure

```
Assignment 4/
├── docker-compose.yaml           # Orchestration configuration
├── README.md                     # This file
│
├── jupyter_app/                  # Jupyter service
│   ├── Dockerfile
│   ├── requirements.txt
│   └── notebooks/
│       └── notebook.ipynb       # Main pipeline notebook
│
├── mlflow_server/               # MLflow service
│   ├── Dockerfile
│   ├── mlflow.db                # SQLite backend (auto-created)
│   ├── artifacts/               # Model artifacts
│   └── mlruns/                  # Experiment runs
│
├── data/                        # Datasets (mounted)
│   └── images/
│       ├── coco8/              # COCO8 dataset
│       ├── coco128/            # COCO128 dataset
│       └── voc/                # VOC dataset
│
├── models/                      # Saved models (mounted)
│   ├── yolo/                   # YOLO model weights
│   └── openvino/               # OpenVINO IR models
│
└── notebooks/                   # Additional notebooks
    └── data/images/
        ├── coco8.yaml          # COCO8 config
        └── coco128.yaml        # COCO128 config
```

## Prerequisites

- Docker Desktop installed and running
- At least 8GB RAM available
- 10GB free disk space

## Quick Start

### 1. Build and Start Services

```powershell
# Build the containers
docker-compose build

# Start the services
docker-compose up -d

# Check if services are running
docker-compose ps
```

Expected output:
```
NAME                IMAGE                      STATUS          PORTS
mlflow              assignment4-mlflow         Up              0.0.0.0:5000->5000/tcp
test-model          assignment4-jupyter        Up              0.0.0.0:8889->8888/tcp
```

### 2. Access Services

- **Jupyter Lab**: http://localhost:8889
- **MLflow UI**: http://localhost:5000

### 3. Run the Pipeline

1. Open Jupyter Lab at http://localhost:8889
2. Navigate to `notebooks/notebook.ipynb`
3. Run all cells sequentially (Cell → Run All)

## Pipeline Tasks

### Task 1: YOLO Inference + MLflow Integration

**What it does:**
- Loads pre-trained YOLOv8 model
- Runs object detection on sample images
- Logs metrics (inference time, detection counts)
- Saves predicted images with bounding boxes to MLflow

**Key Metrics Logged:**
- `yolo_model_load_ms`: Model loading time
- `yolo_avg_infer_ms`: Average inference time per image
- `yolo_total_boxes`: Total detections across all images
- `yolo_avg_boxes_per_image`: Average detections per image

**Artifacts:**
- Predicted images with bounding boxes

### Task 2: OpenVINO Export + Inference

**What it does:**
- Exports YOLO model to OpenVINO IR format (.xml + .bin)
- Compiles model for CPU optimization
- Runs inference and compares performance with YOLO
- Logs OpenVINO artifacts to MLflow

**Key Metrics Logged:**
- `openvino_export_ms`: Model export time
- `openvino_compile_ms`: Model compilation time
- `openvino_avg_infer_ms`: Average inference time per image

**Artifacts:**
- OpenVINO IR files (model.xml, model.bin)

**Performance Comparison:**
OpenVINO typically provides 2-3x faster inference on CPU compared to standard YOLO.

### Task 3: Complete ML Pipeline

**Part 1: Data Pipeline**
- Validates dataset structure
- Checks for images and labels
- Counts available samples

**Part 2: ML Pipeline**
- Trains YOLO models on multiple datasets (COCO8, COCO128)
- Logs training parameters and hyperparameters
- Tracks training and validation metrics
- Saves model weights and training plots

**Key Metrics Logged:**
- `training_time_seconds`: Total training duration
- `mAP50`: Mean Average Precision at IoU=0.5
- `mAP50-95`: Mean Average Precision at IoU=0.5:0.95
- Various training metrics (loss, precision, recall)

**Artifacts:**
- Model weights (best.pt, last.pt)
- Training plots (confusion matrix, F1 curve, etc.)

## Viewing Results in MLflow

1. Open http://localhost:5000
2. Click on the `cv-yolo-openvino` experiment
3. Browse runs:
   - `yolo-inference`: Task 1 results
   - `yolo-openvino`: Task 2 results
   - `yolo-training-pipeline`: Task 3 results
     - Nested runs for each dataset (train-coco8, train-coco128)

4. For each run, view:
   - **Parameters**: Configuration settings
   - **Metrics**: Performance measurements (with charts)
   - **Artifacts**: Saved files (images, models, plots)

## Troubleshooting

### Issue: MLflow connection failed

```python
# Check if MLflow container is running
docker ps | grep mlflow

# View MLflow logs
docker logs mlflow

# Restart MLflow
docker-compose restart mlflow
```

### Issue: OpenVINO not available

The notebook handles this gracefully. OpenVINO sections will be skipped if the runtime is not available. Check the requirements.txt includes:
```
openvino>=2025.3.0
openvino-dev>=2025.3.0
```

### Issue: Dataset not found

Ensure datasets are properly mounted:
```powershell
# Check mounted volumes
docker exec test-model ls -la /home/jovyan/data
docker exec test-model ls -la /app/data/images

# Verify dataset structure
docker exec test-model ls -la /app/data/images/coco8
```

### Issue: Out of memory during training

Reduce batch size or image size in the notebook:
```python
datasets_config = [
    {"name": "coco8", "yaml": "coco8.yaml", "epochs": 2, "imgsz": 320},  # Smaller image size
]

# In training code, reduce batch size:
batch=4  # Instead of 8
```

## Configuration

### Environment Variables

Set in `docker-compose.yaml`:
```yaml
environment:
  MLFLOW_TRACKING_URI: http://mlflow:5000
```

### Model Configuration

Edit in notebook:
```python
MODEL_NAME = "yolov8n"  # Options: yolov8n, yolov8s, yolov8m, yolov8l, yolov8x
```

### Dataset Configuration

Edit in notebook:
```python
datasets_config = [
    {"name": "coco8", "yaml": "coco8.yaml", "epochs": 3, "imgsz": 640},
    {"name": "coco128", "yaml": "coco128.yaml", "epochs": 2, "imgsz": 320},
]
```

## Stopping Services

```powershell
# Stop all services
docker-compose down

# Stop and remove volumes (clears all data)
docker-compose down -v
```

## Expected Output

After running all cells, you should see:

1. **Task 1**: 
   - ✅ 5 images processed
   - ✅ Predictions logged to MLflow
   - ✅ Average inference time reported

2. **Task 2**:
   - ✅ Model exported to OpenVINO
   - ✅ IR files logged to MLflow
   - ✅ OpenVINO inference completed

3. **Task 3**:
   - ✅ Datasets validated
   - ✅ Models trained on COCO8 and COCO128
   - ✅ Training metrics and weights logged

## Performance Benchmarks

Typical results on a modern CPU:

| Metric                    | YOLO (PyTorch) | OpenVINO (CPU) |
|---------------------------|----------------|----------------|
| Model Load Time           | 500-800ms      | 200-400ms      |
| Inference Time (640x640)  | 150-250ms      | 50-100ms       |
| Memory Usage              | ~500MB         | ~200MB         |

## References

- [Ultralytics YOLOv8](https://docs.ultralytics.com/)
- [MLflow Documentation](https://mlflow.org/docs/latest/index.html)
- [OpenVINO Toolkit](https://docs.openvino.ai/)
- [COCO Dataset](https://cocodataset.org/)

## License

This project is for educational purposes as part of Assignment 4.
