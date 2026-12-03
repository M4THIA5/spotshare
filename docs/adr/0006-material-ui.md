# ADR-0006 — Package `material_ui`

- Statut : acceptée
- Date : 03/12/2026

## Contexte

Depuis Flutter 3.47, `package:flutter/material.dart` est déprécié au profit du package Material officiel découplé du SDK.

## Décision

Importer `package:material_ui/material_ui.dart` partout, jamais `package:flutter/material.dart`.

## Conséquences

- ✅ Pas d'avertissements de dépréciation, composants Material 3 à jour.
- ❌ Certains exemples en ligne utilisent encore l'ancien import : à adapter.
