from .knn import knn_modeli_olustur
from .random_forest import random_forest_modeli_olustur
from .decision_tree import decision_tree_modeli_olustur
from .svm import svm_modeli_olustur
from .naive_bayes import naive_bayes_modeli_olustur
from .lojistik_regresyon import lojistik_regresyon_modeli_olustur


def modelleri_olustur():

    modeller = {
        "KNN": knn_modeli_olustur(),
        "Random Forest": random_forest_modeli_olustur(),
        "Decision Tree": decision_tree_modeli_olustur(),
        "SVM": svm_modeli_olustur(),
        "Naive Bayes": naive_bayes_modeli_olustur(),
        "Lojistik Regresyon": lojistik_regresyon_modeli_olustur()
    }

    return modeller