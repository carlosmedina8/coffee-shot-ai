import os
import cv2
from pathlib import Path
import shutil

RAW_DIR = Path("dataset/raw")
TRAIN_DIR = Path("dataset/train")

# Las clases que vas a usar en tu modelo
CLASSES = [
    "espresso",
    "doppio",
    "ristretto",
    "lungo",
    "over_extracted",
    "under_extracted",
    "unknown"
]

# Crear carpetas si no existen
for c in CLASSES:
    (TRAIN_DIR / c).mkdir(parents=True, exist_ok=True)

# Obtener imágenes
imagenes = list(RAW_DIR.glob("*.*"))

print("=== ETIQUETADOR DE IMÁGENES ===")
print("Se encontraron", len(imagenes), "imágenes.")
print("Clases disponibles:")
for i, c in enumerate(CLASSES):
    print(f"[{i}] {c}")

print("\nPresiona la tecla con el número de la clase.\n")

for img_path in imagenes:
    img = cv2.imread(str(img_path))

    if img is None:
        print("No se pudo cargar:", img_path)
        continue

    # Reducir tamaño para mostrar
    escala = 600 / max(img.shape[0], img.shape[1])
    img_resized = cv2.resize(img, None, fx=escala, fy=escala)

    cv2.imshow("Imagen", img_resized)
    print("\nImagen:", img_path.name)
    print("Selecciona la clase (número): ", end="", flush=True)
    
    key = cv2.waitKey(0)

    if key == 27:  # ESC para salir
        print("Saliendo...")
        break

    idx = key - ord('0')

    if idx < 0 or idx >= len(CLASSES):
        print("Clase inválida, se marca como 'unknown'")
        clase = "unknown"
    else:
        clase = CLASSES[idx]

    destino = TRAIN_DIR / clase / img_path.name
    shutil.move(str(img_path), str(destino))
    print(" → Movida a:", clase)

cv2.destroyAllWindows()
print("Etiquetado terminado.")
