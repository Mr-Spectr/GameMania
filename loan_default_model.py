from __future__ import annotations

import argparse
import json
from dataclasses import dataclass
from pathlib import Path

import numpy as np
import pandas as pd


TARGET_COL = "not.fully.paid"
CAT_COL = "purpose"
DEFAULT_DATA_PATH = Path(r"M:\Abhay\Downlodes\Lending_Club_Datasets_new\loan_data.csv")
DEFAULT_OUTPUT_DIR = Path(r"P:\PROJECTS")
RANDOM_SEED = 42
CORR_THRESHOLD = 0.70


def set_seed(seed: int) -> np.random.Generator:
    np.random.seed(seed)
    return np.random.default_rng(seed)


def stratified_split(df: pd.DataFrame, test_size: float, rng: np.random.Generator) -> tuple[pd.DataFrame, pd.DataFrame]:
    train_parts: list[pd.DataFrame] = []
    test_parts: list[pd.DataFrame] = []

    for _, group in df.groupby(TARGET_COL, sort=False):
        idx = group.index.to_numpy().copy()
        rng.shuffle(idx)
        n_test = max(1, int(round(len(idx) * test_size)))
        test_idx = idx[:n_test]
        train_idx = idx[n_test:]
        test_parts.append(df.loc[test_idx])
        train_parts.append(df.loc[train_idx])

    train_df = pd.concat(train_parts, axis=0).sample(frac=1.0, random_state=RANDOM_SEED).reset_index(drop=True)
    test_df = pd.concat(test_parts, axis=0).sample(frac=1.0, random_state=RANDOM_SEED).reset_index(drop=True)
    return train_df, test_df


def compute_strong_correlations(df: pd.DataFrame, feature_cols: list[str], threshold: float = CORR_THRESHOLD) -> list[tuple[str, str, float]]:
    corr = df[feature_cols].corr(numeric_only=True).abs()
    pairs: list[tuple[str, str, float]] = []

    for i, left in enumerate(feature_cols):
        for j in range(i + 1, len(feature_cols)):
            right = feature_cols[j]
            value = float(corr.loc[left, right])
            if value >= threshold:
                pairs.append((left, right, value))

    pairs.sort(key=lambda item: item[2], reverse=True)
    return pairs


@dataclass
class TabularPreprocessor:
    numeric_cols: list[str]
    categorical_col: str = CAT_COL
    means: pd.Series | None = None
    stds: pd.Series | None = None
    dummy_cols: list[str] | None = None
    feature_cols_: list[str] | None = None

    def fit(self, df: pd.DataFrame) -> "TabularPreprocessor":
        numeric = df[self.numeric_cols]
        self.means = numeric.mean()
        self.stds = numeric.std(ddof=0).replace(0, 1)

        dummies = pd.get_dummies(df[self.categorical_col], prefix=self.categorical_col, drop_first=True)
        self.dummy_cols = list(dummies.columns)
        transformed = self._transform_frame(df)
        self.feature_cols_ = list(transformed.columns)
        return self

    def _transform_frame(self, df: pd.DataFrame) -> pd.DataFrame:
        assert self.means is not None and self.stds is not None and self.dummy_cols is not None

        numeric = (df[self.numeric_cols] - self.means) / self.stds
        dummies = pd.get_dummies(df[self.categorical_col], prefix=self.categorical_col, drop_first=True)
        dummies = dummies.reindex(columns=self.dummy_cols, fill_value=0)
        transformed = pd.concat([numeric.reset_index(drop=True), dummies.reset_index(drop=True)], axis=1)
        return transformed

    def transform(self, df: pd.DataFrame) -> np.ndarray:
        transformed = self._transform_frame(df)
        assert self.feature_cols_ is not None
        transformed = transformed.reindex(columns=self.feature_cols_, fill_value=0)
        return transformed.to_numpy(dtype=np.float64)

    def fit_transform(self, df: pd.DataFrame) -> np.ndarray:
        self.fit(df)
        return self.transform(df)


def sigmoid(x: np.ndarray) -> np.ndarray:
    x = np.clip(x, -50, 50)
    return 1.0 / (1.0 + np.exp(-x))


def relu(x: np.ndarray) -> np.ndarray:
    return np.maximum(0.0, x)


def relu_grad(x: np.ndarray) -> np.ndarray:
    return (x > 0).astype(np.float64)


def binary_metrics(y_true: np.ndarray, y_prob: np.ndarray, threshold: float = 0.5) -> dict[str, float]:
    y_true = y_true.astype(int).reshape(-1)
    y_pred = (y_prob.reshape(-1) >= threshold).astype(int)

    tp = int(np.sum((y_true == 1) & (y_pred == 1)))
    tn = int(np.sum((y_true == 0) & (y_pred == 0)))
    fp = int(np.sum((y_true == 0) & (y_pred == 1)))
    fn = int(np.sum((y_true == 1) & (y_pred == 0)))

    accuracy = (tp + tn) / max(1, len(y_true))
    precision = tp / max(1, tp + fp)
    recall = tp / max(1, tp + fn)
    f1 = 2 * precision * recall / max(1e-12, precision + recall)
    return {
        "accuracy": accuracy,
        "precision": precision,
        "recall": recall,
        "f1": f1,
        "tp": tp,
        "tn": tn,
        "fp": fp,
        "fn": fn,
    }


def roc_auc_score(y_true: np.ndarray, y_score: np.ndarray) -> float:
    y_true = y_true.astype(int).reshape(-1)
    y_score = y_score.reshape(-1)
    n_pos = int(np.sum(y_true == 1))
    n_neg = int(np.sum(y_true == 0))
    if n_pos == 0 or n_neg == 0:
        return 0.5

    order = np.argsort(y_score)
    ranks = np.empty_like(order, dtype=np.float64)
    ranks[order] = np.arange(1, len(y_score) + 1, dtype=np.float64)
    sum_pos_ranks = float(np.sum(ranks[y_true == 1]))
    auc = (sum_pos_ranks - n_pos * (n_pos + 1) / 2.0) / (n_pos * n_neg)
    return float(auc)


def weighted_binary_cross_entropy(y_true: np.ndarray, y_prob: np.ndarray, sample_weight: np.ndarray | None = None) -> float:
    eps = 1e-7
    y_true = y_true.reshape(-1, 1)
    y_prob = np.clip(y_prob.reshape(-1, 1), eps, 1 - eps)
    if sample_weight is None:
        sample_weight = np.ones_like(y_true)
    else:
        sample_weight = sample_weight.reshape(-1, 1)
    weighted = -(sample_weight * (y_true * np.log(y_prob) + (1 - y_true) * np.log(1 - y_prob)))
    return float(np.sum(weighted) / np.sum(sample_weight))


def best_threshold(y_true: np.ndarray, y_prob: np.ndarray) -> tuple[float, float]:
    thresholds = np.linspace(0.05, 0.95, 181)
    best_t = 0.5
    best_f1 = -1.0
    for t in thresholds:
        f1 = binary_metrics(y_true, y_prob, threshold=t)["f1"]
        if f1 > best_f1:
            best_f1 = f1
            best_t = float(t)
    return best_t, best_f1


class MLPBinaryClassifier:
    def __init__(
        self,
        input_dim: int,
        hidden_dims: tuple[int, int] = (32, 16),
        learning_rate: float = 0.001,
        l2: float = 1e-4,
        batch_size: int = 64,
        epochs: int = 250,
        patience: int = 25,
        seed: int = RANDOM_SEED,
    ) -> None:
        self.input_dim = input_dim
        self.hidden_dims = hidden_dims
        self.learning_rate = learning_rate
        self.l2 = l2
        self.batch_size = batch_size
        self.epochs = epochs
        self.patience = patience
        self.rng = np.random.default_rng(seed)

        h1, h2 = hidden_dims
        self.W1 = self.rng.normal(0, np.sqrt(2.0 / input_dim), size=(input_dim, h1))
        self.b1 = np.zeros((1, h1))
        self.W2 = self.rng.normal(0, np.sqrt(2.0 / h1), size=(h1, h2))
        self.b2 = np.zeros((1, h2))
        self.W3 = self.rng.normal(0, np.sqrt(2.0 / h2), size=(h2, 1))
        self.b3 = np.zeros((1, 1))

        self._adam_state = {
            "mW1": np.zeros_like(self.W1),
            "vW1": np.zeros_like(self.W1),
            "mb1": np.zeros_like(self.b1),
            "vb1": np.zeros_like(self.b1),
            "mW2": np.zeros_like(self.W2),
            "vW2": np.zeros_like(self.W2),
            "mb2": np.zeros_like(self.b2),
            "vb2": np.zeros_like(self.b2),
            "mW3": np.zeros_like(self.W3),
            "vW3": np.zeros_like(self.W3),
            "mb3": np.zeros_like(self.b3),
            "vb3": np.zeros_like(self.b3),
            "t": 0,
        }

    def _forward(self, X: np.ndarray) -> dict[str, np.ndarray]:
        z1 = X @ self.W1 + self.b1
        a1 = relu(z1)
        z2 = a1 @ self.W2 + self.b2
        a2 = relu(z2)
        z3 = a2 @ self.W3 + self.b3
        p = sigmoid(z3)
        return {"X": X, "z1": z1, "a1": a1, "z2": z2, "a2": a2, "z3": z3, "p": p}

    def _update_adam(self, name: str, param: np.ndarray, grad: np.ndarray, step: int) -> np.ndarray:
        state = self._adam_state
        beta1, beta2 = 0.9, 0.999
        eps = 1e-8
        mt = "m" + name
        vt = "v" + name
        state[mt] = beta1 * state[mt] + (1 - beta1) * grad
        state[vt] = beta2 * state[vt] + (1 - beta2) * (grad * grad)
        m_hat = state[mt] / (1 - beta1 ** step)
        v_hat = state[vt] / (1 - beta2 ** step)
        param -= self.learning_rate * m_hat / (np.sqrt(v_hat) + eps)
        return param

    def _train_batch(self, X: np.ndarray, y: np.ndarray, sample_weight: np.ndarray) -> float:
        cache = self._forward(X)
        p = cache["p"]
        n = X.shape[0]

        weight_sum = np.sum(sample_weight)
        dz3 = (p - y) * sample_weight / max(weight_sum, 1e-12)
        dW3 = cache["a2"].T @ dz3 + self.l2 * self.W3
        db3 = np.sum(dz3, axis=0, keepdims=True)

        da2 = dz3 @ self.W3.T
        dz2 = da2 * relu_grad(cache["z2"])
        dW2 = cache["a1"].T @ dz2 + self.l2 * self.W2
        db2 = np.sum(dz2, axis=0, keepdims=True)

        da1 = dz2 @ self.W2.T
        dz1 = da1 * relu_grad(cache["z1"])
        dW1 = cache["X"].T @ dz1 + self.l2 * self.W1
        db1 = np.sum(dz1, axis=0, keepdims=True)

        self._adam_state["t"] += 1
        step = self._adam_state["t"]
        self.W3 = self._update_adam("W3", self.W3, dW3, step)
        self.b3 = self._update_adam("b3", self.b3, db3, step)
        self.W2 = self._update_adam("W2", self.W2, dW2, step)
        self.b2 = self._update_adam("b2", self.b2, db2, step)
        self.W1 = self._update_adam("W1", self.W1, dW1, step)
        self.b1 = self._update_adam("b1", self.b1, db1, step)

        loss = weighted_binary_cross_entropy(y, p, sample_weight) + 0.5 * self.l2 * (
            float(np.sum(self.W1 * self.W1)) + float(np.sum(self.W2 * self.W2)) + float(np.sum(self.W3 * self.W3))
        )
        return loss

    def fit(self, X_train: np.ndarray, y_train: np.ndarray, X_val: np.ndarray, y_val: np.ndarray, pos_weight: float) -> dict[str, list[float]]:
        history = {"train_loss": [], "val_loss": []}
        best_state = None
        best_val_loss = float("inf")
        epochs_without_improvement = 0

        sample_weight_train = np.where(y_train.reshape(-1, 1) == 1, pos_weight, 1.0).astype(np.float64)
        sample_weight_val = np.where(y_val.reshape(-1, 1) == 1, pos_weight, 1.0).astype(np.float64)

        for epoch in range(self.epochs):
            order = self.rng.permutation(len(X_train))
            X_train_shuffled = X_train[order]
            y_train_shuffled = y_train[order]
            sw_train_shuffled = sample_weight_train[order]

            batch_losses = []
            for start in range(0, len(X_train_shuffled), self.batch_size):
                end = start + self.batch_size
                xb = X_train_shuffled[start:end]
                yb = y_train_shuffled[start:end]
                wb = sw_train_shuffled[start:end]
                batch_losses.append(self._train_batch(xb, yb, wb))

            train_prob = self.predict_proba(X_train)
            val_prob = self.predict_proba(X_val)
            train_loss = weighted_binary_cross_entropy(y_train, train_prob, sample_weight_train)
            val_loss = weighted_binary_cross_entropy(y_val, val_prob, sample_weight_val)
            history["train_loss"].append(train_loss)
            history["val_loss"].append(val_loss)

            if val_loss < best_val_loss - 1e-5:
                best_val_loss = val_loss
                best_state = self._snapshot()
                epochs_without_improvement = 0
            else:
                epochs_without_improvement += 1

            if epochs_without_improvement >= self.patience:
                break

        if best_state is not None:
            self._restore(best_state)
        return history

    def _snapshot(self) -> dict[str, np.ndarray]:
        return {
            "W1": self.W1.copy(),
            "b1": self.b1.copy(),
            "W2": self.W2.copy(),
            "b2": self.b2.copy(),
            "W3": self.W3.copy(),
            "b3": self.b3.copy(),
        }

    def _restore(self, state: dict[str, np.ndarray]) -> None:
        self.W1 = state["W1"].copy()
        self.b1 = state["b1"].copy()
        self.W2 = state["W2"].copy()
        self.b2 = state["b2"].copy()
        self.W3 = state["W3"].copy()
        self.b3 = state["b3"].copy()

    def predict_proba(self, X: np.ndarray) -> np.ndarray:
        return self._forward(X)["p"].reshape(-1)

    def save(self, path: Path) -> None:
        np.savez(
            path,
            W1=self.W1,
            b1=self.b1,
            W2=self.W2,
            b2=self.b2,
            W3=self.W3,
            b3=self.b3,
        )


def build_report(
    dataset_path: Path,
    out_path: Path,
    dropped_features: list[str],
    strong_pairs: list[tuple[str, str, float]],
    class_counts: dict[int, int],
    threshold: float,
    test_prob: np.ndarray,
    y_test: np.ndarray,
    metrics_05: dict[str, float],
    metrics_best: dict[str, float],
    auc: float,
    history: dict[str, list[float]],
) -> None:
    lines = []
    lines.append("# Lending Club Loan Default Analysis")
    lines.append("")
    lines.append(f"- Source data: `{dataset_path}`")
    lines.append(f"- Target: `{TARGET_COL}`")
    if dropped_features:
        lines.append("- Dropped highly correlated feature(s): " + ", ".join(f"`{name}`" for name in dropped_features))
    else:
        lines.append("- Dropped highly correlated feature(s): none")
    if strong_pairs:
        lines.append("- Strong correlation pairs:")
        for left, right, value in strong_pairs:
            lines.append(f"  - `{left}` and `{right}` = {value:.4f}")
    lines.append("")
    lines.append("## Class Balance")
    lines.append(f"- Fully paid: {class_counts[0]}")
    lines.append(f"- Not fully paid: {class_counts[1]}")
    lines.append("")
    lines.append("## Model")
    lines.append("- Architecture: 2 hidden layers (32, 16) with ReLU and sigmoid output")
    lines.append(f"- Decision threshold selected on validation set: {threshold:.2f}")
    lines.append("")
    lines.append("## Test Metrics")
    lines.append(f"- ROC AUC: {auc:.4f}")
    lines.append(f"- Accuracy @ 0.50: {metrics_05['accuracy']:.4f}")
    lines.append(f"- F1 @ 0.50: {metrics_05['f1']:.4f}")
    lines.append(f"- Accuracy @ best threshold: {metrics_best['accuracy']:.4f}")
    lines.append(f"- Precision @ best threshold: {metrics_best['precision']:.4f}")
    lines.append(f"- Recall @ best threshold: {metrics_best['recall']:.4f}")
    lines.append(f"- F1 @ best threshold: {metrics_best['f1']:.4f}")
    lines.append("")
    lines.append("## Training Trace")
    lines.append(f"- Epochs trained: {len(history['train_loss'])}")
    lines.append(f"- Final train loss: {history['train_loss'][-1]:.4f}")
    lines.append(f"- Final val loss: {history['val_loss'][-1]:.4f}")
    lines.append("")
    lines.append("## Prediction Snapshot")
    preview = min(10, len(test_prob))
    for i in range(preview):
        lines.append(f"- Row {i+1}: prob_default={test_prob[i]:.4f}, actual={int(y_test[i])}")

    out_path.write_text("\n".join(lines), encoding="utf-8")


def run_pipeline(data_path: Path = DEFAULT_DATA_PATH, output_dir: Path = DEFAULT_OUTPUT_DIR) -> dict[str, object]:
    rng = set_seed(RANDOM_SEED)

    output_dir.mkdir(parents=True, exist_ok=True)

    df = pd.read_csv(data_path)
    if TARGET_COL not in df.columns:
        raise ValueError(f"Expected target column '{TARGET_COL}' in {data_path}")

    class_counts = df[TARGET_COL].value_counts().sort_index().to_dict()
    feature_cols = [c for c in df.columns if c not in {TARGET_COL, CAT_COL}]
    strong_pairs = compute_strong_correlations(df, feature_cols)
    target_corr = df[feature_cols + [TARGET_COL]].corr(numeric_only=True)[TARGET_COL].abs().drop(TARGET_COL)
    dropped_features: set[str] = set()
    for left, right, _ in strong_pairs:
        if left in dropped_features or right in dropped_features:
            continue
        drop_name = left if float(target_corr[left]) < float(target_corr[right]) else right
        dropped_features.add(drop_name)
    feature_cols = [c for c in feature_cols if c not in dropped_features]

    train_df, test_df = stratified_split(df, test_size=0.20, rng=rng)
    train_df, val_df = stratified_split(train_df, test_size=0.20, rng=rng)

    numeric_cols = [c for c in feature_cols if c != CAT_COL]
    preprocessor = TabularPreprocessor(numeric_cols=numeric_cols)
    X_train = preprocessor.fit_transform(train_df)
    X_val = preprocessor.transform(val_df)
    X_test = preprocessor.transform(test_df)

    y_train = train_df[TARGET_COL].to_numpy(dtype=np.float64).reshape(-1, 1)
    y_val = val_df[TARGET_COL].to_numpy(dtype=np.float64).reshape(-1, 1)
    y_test = test_df[TARGET_COL].to_numpy(dtype=np.float64).reshape(-1, 1)

    n_pos = max(1, int(np.sum(y_train == 1)))
    n_neg = max(1, int(np.sum(y_train == 0)))
    pos_weight = n_neg / n_pos

    model = MLPBinaryClassifier(input_dim=X_train.shape[1], seed=RANDOM_SEED)
    history = model.fit(X_train, y_train, X_val, y_val, pos_weight=pos_weight)

    val_prob = model.predict_proba(X_val)
    threshold, _ = best_threshold(y_val, val_prob)

    test_prob = model.predict_proba(X_test)
    metrics_05 = binary_metrics(y_test, test_prob, threshold=0.5)
    metrics_best = binary_metrics(y_test, test_prob, threshold=threshold)
    auc = roc_auc_score(y_test, test_prob)

    model_path = output_dir / "loan_default_mlp.npz"
    meta_path = output_dir / "loan_default_preprocessing.json"
    report_path = output_dir / "loan_default_report.md"
    model.save(model_path)

    metadata = {
        "target": TARGET_COL,
        "dropped_features": sorted(dropped_features),
        "numeric_cols": numeric_cols,
        "dummy_cols": preprocessor.dummy_cols,
        "feature_cols": preprocessor.feature_cols_,
        "threshold": threshold,
        "pos_weight": pos_weight,
        "class_counts": class_counts,
    }
    meta_path.write_text(json.dumps(metadata, indent=2), encoding="utf-8")

    build_report(
        dataset_path=data_path,
        out_path=report_path,
        dropped_features=sorted(dropped_features),
        strong_pairs=strong_pairs,
        class_counts=class_counts,
        threshold=threshold,
        test_prob=test_prob,
        y_test=y_test.reshape(-1),
        metrics_05=metrics_05,
        metrics_best=metrics_best,
        auc=auc,
        history=history,
    )

    print("Model training complete.")
    print(f"Data path: {data_path}")
    print(f"Feature columns: {len(preprocessor.feature_cols_)}")
    print(f"Strong correlation pairs: {strong_pairs}")
    print(f"Selected threshold: {threshold:.2f}")
    print(f"Test ROC AUC: {auc:.4f}")
    print(f"Test metrics @ 0.50: {metrics_05}")
    print(f"Test metrics @ best threshold: {metrics_best}")
    print(f"Saved model: {model_path}")
    print(f"Saved metadata: {meta_path}")
    print(f"Saved report: {report_path}")

    return {
        "data_path": data_path,
        "output_dir": output_dir,
        "model_path": model_path,
        "metadata_path": meta_path,
        "report_path": report_path,
        "threshold": threshold,
        "auc": auc,
        "metrics_05": metrics_05,
        "metrics_best": metrics_best,
    }


def main() -> None:
    parser = argparse.ArgumentParser(description="Train a loan default prediction model.")
    parser.add_argument("--data", type=Path, default=DEFAULT_DATA_PATH, help="Path to loan_data.csv")
    parser.add_argument("--output-dir", type=Path, default=DEFAULT_OUTPUT_DIR, help="Directory for artifacts")
    args = parser.parse_args()

    run_pipeline(data_path=args.data, output_dir=args.output_dir)


if __name__ == "__main__":
    main()
