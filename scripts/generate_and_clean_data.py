import pandas as pd

def verify_dataset():
    df = pd.read_csv('../data/clean_superstore_sales.csv')
    print("Dataset Summary:")
    print(f"Total Rows: {len(df)}")
    print(f"Total Sales: ${df['sales'].sum():,.2f}")
    print(f"Total Profit: ${df['profit'].sum():,.2f}")
    print(f"Average Discount: {df['discount'].mean()*100:.2f}%")

if __name__ == '__main__':
    verify_dataset()
