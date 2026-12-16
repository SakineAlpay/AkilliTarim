from sklearn.tree import DecisionTreeClassifier


def decision_tree_modeli_olustur():

    model = DecisionTreeClassifier(
        criterion="gini",
        splitter="best",
        max_depth=None,
        min_samples_split=2,
        min_samples_leaf=1,
        random_state=42
    )

    return model