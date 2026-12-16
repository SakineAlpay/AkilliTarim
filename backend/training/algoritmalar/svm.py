from sklearn.svm import SVC
from sklearn.preprocessing import StandardScaler
from sklearn.pipeline import Pipeline
from sklearn.calibration import CalibratedClassifierCV


def svm_modeli_olustur():

    temel_model = Pipeline([
        (
            "olceklendirme",
            StandardScaler()
        ),
        (
            "algoritma",
            SVC(
                C=1.0,
                kernel="rbf",
                gamma="scale",
                random_state=42
            )
        )
    ])

    model = CalibratedClassifierCV(
        estimator=temel_model,
        method="sigmoid",
        cv=5,
        ensemble=False
    )

    return model