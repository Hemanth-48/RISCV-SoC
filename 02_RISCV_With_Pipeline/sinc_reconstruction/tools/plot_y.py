import matplotlib.pyplot as plt

y = [int(line) / 16384.0 for line in open("y_values.txt")]  # Q14 -> float

plt.figure(figsize=(9, 4))
plt.plot(y, marker="o", color="crimson")
plt.title("Sinc-reconstructed signal y[k] (from RTL simulation)")
plt.xlabel("k")
plt.ylabel("amplitude")
plt.grid(True)
plt.tight_layout()
plt.savefig("y_plot.png")
plt.show()