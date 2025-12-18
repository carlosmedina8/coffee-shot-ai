import os
import random
import shutil

DATASET_DIR = "dataset/train"
FINAL_DIR = "dataset/final"

SPLITS = {
    "train": 0.7,
    "val": 0.2,
    "test": 0.1
}

def ensure_dir(path):
    if not os.path.exists(path):
        os.makedirs(path)

def split_dataset():
    ensure_dir(FINAL_DIR)

    classes = os.listdir(DATASET_DIR)

    for cls in classes:
        cls_path = os.path.join(DATASET_DIR, cls)
        if not os.path.isdir(cls_path):
            continue

        images = os.listdir(cls_path)
        random.shuffle(images)

        total = len(images)
        train_end = int(total * SPLITS["train"])
        val_end = train_end + int(total * SPLITS["val"])

        data_split = {
            "train": images[:train_end],
            "val": images[train_end:val_end],
            "test": images[val_end:]
        }

        for split, imgs in data_split.items():
            split_dir = os.path.join(FINAL_DIR, split, cls)
            ensure_dir(split_dir)

            for img in imgs:
                src = os.path.join(cls_path, img)
                dst = os.path.join(split_dir, img)
                shutil.copy(src, dst)

    print("✔ Dataset dividido correctamente (train/val/test)")

if __name__ == "__main__":
    split_dataset()