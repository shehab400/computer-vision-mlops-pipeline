# Quick Reference Guide

## Common Commands

### Start/Stop Services
```powershell
# Start everything
docker-compose up -d

# Stop everything
docker-compose down

# Restart a service
docker-compose restart jupyter
docker-compose restart mlflow

# View service status
docker-compose ps
```

### View Logs
```powershell
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f jupyter
docker-compose logs -f mlflow

# Last 100 lines
docker-compose logs --tail=100 jupyter
```

### Access Services
```powershell
# Jupyter Lab
start http://localhost:8889

# MLflow UI
start http://localhost:5000
```

### Execute Commands in Containers
```powershell
# Open bash in Jupyter container
docker exec -it test-model bash

# Run Python script
docker exec test-model python /home/jovyan/notebooks/verify_setup.py

# Check Python packages
docker exec test-model pip list

# Check file system
docker exec test-model ls -la /home/jovyan/data/images
```

### Debugging
```powershell
# Check if containers are running
docker ps

# Inspect container details
docker inspect test-model
docker inspect mlflow

# Check network connectivity
docker exec test-model ping -c 3 mlflow

# Test MLflow connection from Jupyter
docker exec test-model python -c "import mlflow; mlflow.set_tracking_uri('http://mlflow:5000'); print('Connected!')"
```

### Data Management
```powershell
# View datasets
docker exec test-model ls -la /app/data/images/

# Count images in COCO8
docker exec test-model find /app/data/images/coco8 -name "*.jpg" | wc -l

# Check model directory
docker exec test-model ls -la /app/models/
```

### Clean Up
```powershell
# Stop and remove containers
docker-compose down

# Remove containers and volumes
docker-compose down -v

# Remove all related images
docker-compose down --rmi all

# Remove everything including volumes
docker-compose down -v --rmi all

# Prune Docker system
docker system prune -a
```

## Notebook Operations

### Run Specific Tasks
```python
# In Jupyter notebook, you can run tasks individually:

# Task 1 only: Run cells 1-6
# Task 2 only: Run cells 1-5, then 7
# Task 3 only: Run cells 1-5, then 8-9
```

### Modify Configuration
```python
# Change model size (in cell 4)
MODEL_NAME = "yolov8s"  # Options: yolov8n, yolov8s, yolov8m, yolov8l, yolov8x

# Reduce training time (in cell 9)
datasets_config = [
    {"name": "coco8", "yaml": "coco8.yaml", "epochs": 1, "imgsz": 320},
]

# Change number of sample images (in cell 6)
sample_images = get_sample_images(coco8_images, max_images=3)
```

### View MLflow Runs Programmatically
```python
import mlflow
from mlflow import MlflowClient

mlflow.set_tracking_uri("http://mlflow:5000")
client = MlflowClient()

# List experiments
experiments = client.search_experiments()
for exp in experiments:
    print(f"Experiment: {exp.name} (ID: {exp.experiment_id})")

# List runs in an experiment
runs = client.search_runs(experiment_ids=["1"])
for run in runs:
    print(f"Run: {run.info.run_name} - {run.info.status}")
    print(f"Metrics: {run.data.metrics}")
    print(f"Params: {run.data.params}")
```

## Troubleshooting

### Issue: Container won't start
```powershell
# Check logs
docker-compose logs jupyter

# Rebuild
docker-compose build --no-cache jupyter
docker-compose up -d
```

### Issue: MLflow not accessible
```powershell
# Check if service is running
docker-compose ps mlflow

# Restart MLflow
docker-compose restart mlflow

# Check logs
docker-compose logs mlflow
```

### Issue: Dataset not found
```powershell
# Verify mount points
docker exec test-model ls /home/jovyan/data/images
docker exec test-model ls /app/data/images

# Check if data exists on host
ls "d:\college\senior 2 first term\AI\Assignment 4\data\images"
```

### Issue: Out of memory
```python
# In notebook, reduce batch size:
batch=2  # instead of 8

# Or reduce image size:
imgsz=320  # instead of 640
```

### Issue: Training too slow
```python
# Use smaller dataset
datasets_config = [
    {"name": "coco8", "yaml": "coco8.yaml", "epochs": 1, "imgsz": 320},
]

# Reduce workers
workers=1  # in training config
```

## MLflow UI Navigation

### View Experiments
1. Open http://localhost:5000
2. Click on `cv-yolo-openvino` experiment
3. See list of all runs

### Compare Runs
1. Select multiple runs using checkboxes
2. Click "Compare" button
3. View metrics side-by-side

### View Artifacts
1. Click on a run name
2. Navigate to "Artifacts" tab
3. Click on files to view/download

### View Metrics Over Time
1. Click on a run
2. Navigate to "Metrics" tab
3. View charts and graphs

## Performance Tips

### Faster Training
- Use smaller datasets (coco8 instead of coco128)
- Reduce epochs (1-2 instead of 3-5)
- Reduce image size (320 instead of 640)
- Reduce batch size (4 instead of 8)

### Faster Inference
- Use OpenVINO (2-3x faster than YOLO)
- Process images in batches
- Reduce image resolution

### Save Disk Space
```powershell
# Clean up old runs
docker exec mlflow rm -rf /mlflow/mlruns/*

# Clean up artifacts
docker exec mlflow rm -rf /mlflow/artifacts/*

# Prune Docker
docker system prune -a
```

## Environment Variables

### Set in docker-compose.yaml
```yaml
environment:
  MLFLOW_TRACKING_URI: http://mlflow:5000
  # Add more as needed
```

### Access in notebook
```python
import os
mlflow_uri = os.environ.get("MLFLOW_TRACKING_URI")
```

## File Locations

### Inside Jupyter Container
```
/home/jovyan/
├── notebooks/           # Your notebooks
├── data/               # Datasets (mounted)
├── models/             # Saved models (mounted)
└── output_yolo/        # Generated outputs
```

### Inside MLflow Container
```
/mlflow/
├── mlflow.db           # Experiment metadata
├── artifacts/          # Model artifacts
└── mlruns/            # Run data
```

### On Host Machine
```
Assignment 4/
├── jupyter_app/notebooks/   # Source notebooks
├── data/images/            # Datasets
├── models/                 # Saved models
└── mlflow_server/          # MLflow data
```

## Keyboard Shortcuts (Jupyter Lab)

- `Shift + Enter`: Run cell and move to next
- `Ctrl + Enter`: Run cell
- `A`: Insert cell above
- `B`: Insert cell below
- `DD`: Delete cell
- `M`: Change to markdown
- `Y`: Change to code

## Useful Python Snippets

### Check OpenVINO
```python
try:
    from openvino.runtime import Core
    core = Core()
    print("Available devices:", core.available_devices)
except:
    print("OpenVINO not available")
```

### List YOLO Models
```python
from ultralytics import YOLO
# Available: yolov8n, yolov8s, yolov8m, yolov8l, yolov8x
model = YOLO("yolov8n.pt")
print(model.info())
```

### Check Dataset Structure
```python
from pathlib import Path
data_dir = Path("/app/data/images/coco8")
print(f"Images: {len(list(data_dir.rglob('*.jpg')))}")
print(f"Labels: {len(list(data_dir.rglob('*.txt')))}")
```

---

**Quick Reference Version:** 1.0  
**Last Updated:** December 6, 2025
