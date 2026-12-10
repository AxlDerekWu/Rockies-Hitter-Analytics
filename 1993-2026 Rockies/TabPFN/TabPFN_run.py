import numpy as np
import pandas as pd
from pathlib import Path
from tabpfn import TabPFNRegressor

base_dir = Path(__file__).resolve().parent

recipes = {
    "Gap_basic": "OPS_GAP",
    "Gap_feature": "OPS_GAP",
    "Road_basic": "Away_OPS_vs_MLB",
    "Road_feature": "Away_OPS_vs_MLB"
}

for rec_name, outcome in recipes.items():

    folder = base_dir / rec_name

    for i in range(1, 29):

        output_file = folder / f"pred_{i}.csv"

        # Skip completed folds
        if output_file.exists():
            print(f"{rec_name} | Slice {i} already completed")
            continue

        # Read data
        train = pd.read_csv(folder / f"train_{i}.csv")
        test = pd.read_csv(folder / f"test_{i}.csv")

        # Predictors and outcome
        X_train = train.drop(columns=[outcome])
        y_train = train[outcome]

        X_test = test.drop(columns=[outcome])
        y_test = test[outcome]

        # Fit TabPFN
        model = TabPFNRegressor(random_state=123)

        model.fit(X_train, y_train)

        # Prediction
        pred = model.predict(X_test)

        # Save results
        results = pd.DataFrame({
            "Recipe": rec_name,
            "Slice": i,
            "truth": y_test.to_numpy(),
            ".pred": pred
        })

        temp_file = folder / f"pred_{i}.tmp"
        results.to_csv(temp_file, index=False)
        temp_file.replace(output_file)

        # Display RMSE
        rmse = np.sqrt(
            np.mean((y_test.to_numpy() - pred)**2)
        )

        print(
            f"{rec_name} | Slice {i}/28 | RMSE = {rmse:.6f}",
            flush=True
        )

print("ALL TABPFN MODELS COMPLETED")
