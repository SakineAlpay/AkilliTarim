from sklearn.naive_bayes import GaussianNB


def naive_bayes_modeli_olustur():

    model = GaussianNB(
        var_smoothing=1e-9
    )

    return model