#!/usr/bin/env python3
import sys
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

out = Path('results/figures')
out.mkdir(parents=True, exist_ok=True)
if len(sys.argv) < 2:
    raise SystemExit('Uso: python bin/plot_results.py archivo.eigenvec [archivo.glm.linear]')
pca = pd.read_csv(sys.argv[1], sep=r'\\s+')
pcs = [c for c in pca.columns if c.upper().startswith('PC')]
if len(pcs) >= 2:
    plt.figure()
    plt.scatter(pca[pcs[0]], pca[pcs[1]])
    plt.xlabel(pcs[0]); plt.ylabel(pcs[1]); plt.title('PCA de cepas de S. cerevisiae')
    plt.tight_layout(); plt.savefig(out / 'pca.png', dpi=300); plt.close()
if len(sys.argv) > 2:
    g = pd.read_csv(sys.argv[2], sep=r'\\s+')
    if {'POS', 'P'}.issubset(g.columns):
        g = g.dropna(subset=['P'])
        plt.figure()
        plt.scatter(g['POS'], -np.log10(g['P'].clip(lower=1e-300)), s=8)
        plt.xlabel('Posición genómica'); plt.ylabel('-log10(p)')
        plt.title('GWAS exploratorio'); plt.tight_layout()
        plt.savefig(out / 'manhattan_like.png', dpi=300); plt.close()
