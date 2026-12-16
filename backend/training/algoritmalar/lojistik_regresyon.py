from sklearn.linear_model import LogisticRegression
from sklearn.preprocessing import StandardScaler
from sklearn.pipeline import Pipeline


def lojistik_regresyon_modeli_olustur():

    model = Pipeline([
        (
            "olceklendirme",
            StandardScaler()
        ),
        (
            "algoritma",
            LogisticRegression(
                C=1.0,
                solver="lbfgs",
                max_iter=2000,
                random_state=42
            )
        )
    ])

    return model