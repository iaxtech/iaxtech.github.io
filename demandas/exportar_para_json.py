# -*- coding: utf-8 -*-
"""Converte o banco local (demandas.db) em demandas.json, para importar no site.
Uso:  python exportar_para_json.py              (usa o demandas.db desta pasta)
      python exportar_para_json.py C:\\caminho\\demandas.db"""
import json, os, sqlite3, sys

pasta = os.path.dirname(os.path.abspath(__file__))
origem = sys.argv[1] if len(sys.argv) > 1 else os.path.join(pasta, "demandas.db")
if not os.path.exists(origem):
    sys.exit("Nao encontrei o banco: " + origem)
campos = ["cliente", "titulo", "tipo", "prio", "resp", "prazo", "status", "obs",
          "inicio", "hora_ini", "hora_fim", "dias_ok", "criado"]
con = sqlite3.connect(origem)
con.row_factory = sqlite3.Row
tem = {r["name"] for r in con.execute("PRAGMA table_info(demandas)")}
linhas = []
for r in con.execute("SELECT * FROM demandas ORDER BY id"):
    linhas.append({c: (r[c] if c in tem and r[c] is not None else "") for c in campos})
destino = os.path.join(pasta, "demandas.json")
with open(destino, "w", encoding="utf-8") as f:
    json.dump(linhas, f, ensure_ascii=False, indent=1)
print("%d demandas exportadas para %s" % (len(linhas), destino))
