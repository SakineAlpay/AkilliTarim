from sklearn.neighbors import KNeighborsClassifier
from sklearn.preprocessing import StandardScaler
from sklearn.pipeline import Pipeline


def knn_modeli_olustur():

    model = Pipeline([
        (
            "olceklendirme",
            StandardScaler()
        ),
        (
            "algoritma",
            KNeighborsClassifier(
                n_neighbors=5,
                weights="uniform",
                metric="euclidean"
            )
        )
    ])

    return model