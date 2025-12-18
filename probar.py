from ultralytics import YOLO

# Cargar el modelo entrenado
model = YOLO("runs/classify/train8/weights/best.pt")

# Probar con una imagen
result = model.predict("lungo9.jpg")  # reemplaza por tu imagen

print(result)
