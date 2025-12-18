import os
import shutil
import random

BASE = "dataset/final"
SOURCE = "dataset/train"  # donde están tus carpetas reales

DEST_TRAIN = os.path.join(BASE, "train")
DEST_VAL = os.path.join(BASE, "val")
DEST_TEST = os.path.join(BASE, "test")

SPLIT_TRAIN = 0.7
SPLIT_VAL = 0.2
SPLIT_TEST = 0.1

os.makedirs(DEST_TRAIN, exist_ok=True)
os.makedirs(DEST_VAL, exist_ok=True)
os.makedirs(DEST_TEST, exist_ok=True)

classes = os.listdir(SOURCE)

for cls in classes:
    src = os.path.join(SOURCE, cls)

    if not os.path.isdir(src):
        continue

    imgs = os.listdir(src)
    random.shuffle(imgs)

    n = len(imgs)
    n_train = int(n * SPLIT_TRAIN)
    n_val = int(n * SPLIT_VAL)

    train_imgs = imgs[:n_train]
    val_imgs = imgs[n_train:n_train + n_val]
    test_imgs = imgs[n_train + n_val:]

    for split, split_imgs in zip(
        [DEST_TRAIN, DEST_VAL, DEST_TEST],
        [train_imgs, val_imgs, test_imgs]
    ):
        os.makedirs(os.path.join(split, cls), exist_ok=True)
        for img in split_imgs:
            shutil.copy(
                os.path.join(src, img),
                os.path.join(split, cls, img)
            )

print("Dataset dividido correctamente ✔️")