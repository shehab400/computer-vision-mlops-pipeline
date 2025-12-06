# Assignment 4 - YOLO + MLflow + OpenVINO Pipeline
# Startup Script for Windows PowerShell

Write-Host "=" -NoNewline -ForegroundColor Cyan
Write-Host ("=" * 59) -ForegroundColor Cyan
Write-Host "  Assignment 4: Computer Vision Pipeline" -ForegroundColor Green
Write-Host "  YOLO + MLflow + OpenVINO Integration" -ForegroundColor Green
Write-Host "=" -NoNewline -ForegroundColor Cyan
Write-Host ("=" * 59) -ForegroundColor Cyan
Write-Host ""

# Check if Docker is running
Write-Host "🔍 Checking Docker..." -ForegroundColor Yellow
try {
    $dockerInfo = docker info 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Docker is not running. Please start Docker Desktop." -ForegroundColor Red
        exit 1
    }
    Write-Host "✅ Docker is running" -ForegroundColor Green
} catch {
    Write-Host "❌ Docker not found. Please install Docker Desktop." -ForegroundColor Red
    exit 1
}

Write-Host ""

# Build containers
Write-Host "🔨 Building containers..." -ForegroundColor Yellow
docker-compose build
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Build failed. Please check the error messages above." -ForegroundColor Red
    exit 1
}
Write-Host "✅ Containers built successfully" -ForegroundColor Green

Write-Host ""

# Start services
Write-Host "🚀 Starting services..." -ForegroundColor Yellow
docker-compose up -d
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to start services. Please check the error messages above." -ForegroundColor Red
    exit 1
}
Write-Host "✅ Services started successfully" -ForegroundColor Green

Write-Host ""

# Wait for services to be ready
Write-Host "⏳ Waiting for services to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 5

# Check service status
Write-Host "📊 Service Status:" -ForegroundColor Yellow
docker-compose ps

Write-Host ""

# Test MLflow connection
Write-Host "🔗 Testing MLflow connection..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:5000" -TimeoutSec 5 -UseBasicParsing -ErrorAction Stop
    Write-Host "✅ MLflow UI is accessible" -ForegroundColor Green
} catch {
    Write-Host "⚠️ MLflow UI not yet accessible (this is normal, it may take a few more seconds)" -ForegroundColor Yellow
}

Write-Host ""

# Display access information
Write-Host "=" -NoNewline -ForegroundColor Cyan
Write-Host ("=" * 59) -ForegroundColor Cyan
Write-Host "  🎉 SETUP COMPLETE!" -ForegroundColor Green
Write-Host "=" -NoNewline -ForegroundColor Cyan
Write-Host ("=" * 59) -ForegroundColor Cyan
Write-Host ""
Write-Host "📍 Access Points:" -ForegroundColor Yellow
Write-Host "   Jupyter Lab:  " -NoNewline
Write-Host "http://localhost:8889" -ForegroundColor Cyan
Write-Host "   MLflow UI:    " -NoNewline
Write-Host "http://localhost:5000" -ForegroundColor Cyan
Write-Host ""
Write-Host "📝 Next Steps:" -ForegroundColor Yellow
Write-Host "   1. Open Jupyter Lab in your browser" -ForegroundColor White
Write-Host "   2. Navigate to notebooks/notebook.ipynb" -ForegroundColor White
Write-Host "   3. Run all cells to execute the pipeline" -ForegroundColor White
Write-Host "   4. View results in MLflow UI" -ForegroundColor White
Write-Host ""
Write-Host "⚙️ Useful Commands:" -ForegroundColor Yellow
Write-Host "   View logs:    " -NoNewline
Write-Host "docker-compose logs -f" -ForegroundColor Cyan
Write-Host "   Stop services:" -NoNewline
Write-Host " docker-compose down" -ForegroundColor Cyan
Write-Host "   Restart:      " -NoNewline
Write-Host "docker-compose restart" -ForegroundColor Cyan
Write-Host ""
Write-Host "=" -NoNewline -ForegroundColor Cyan
Write-Host ("=" * 59) -ForegroundColor Cyan
