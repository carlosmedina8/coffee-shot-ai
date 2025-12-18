from ultralytics import YOLO

# Carga un modelo base de clasificación
model = YOLO("yolov8s-cls.pt")

# Entrenamiento
model.train(
    data="dataset/final",  # dataset con train/val/test
    epochs=25,
    imgsz=224,
    batch=16,
)