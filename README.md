# 💎 JEC-63 SuperEnterprise — 63-Bit Sign-Safe Temporal & Metadata Engine

![Status](https://img.shields.io/badge/Status-v1.0.0_Sign--Safe-238636?style=for-the-badge)
![Architecture](https://img.shields.io/badge/Bits-63_Positive_%2B_Bit_63_Guard-58a6ff?style=for-the-badge)
![Stack](https://img.shields.io/badge/Stack-Dart_%7C_Solidity_EVM-0F172A?style=for-the-badge)


> **🇺🇸 English Summary below** | Evolução *Sign-Safe* (63 bits sempre positivos) do algoritmo **Julia Epoch Compact (JEC)** para **Dart** e **Solidity (EVM)**, eliminando divergências de ordenação entre plataformas *signed* (`int64`, `BIGINT`, `long`) e *unsigned* (`uint64`).

---

## 🛡️ Porquê 63 Bits (Sign-Safe)?

No formato de 64 bits, o **Bit 63** funciona como bit de sinal em Dart, Java e PostgreSQL (`BIGINT`), invertendo a ordenação quando o *Header* usa valores `64–127`. O **JEC-63 SuperEnterprise** trava o **Bit 63 em `0` (sempre positivo)** e reserva **6 bits (`0–63`) para o Header/User Space**, garantindo ordenação binária nativa 100% idêntica em qualquer base de dados ou blockchain.

### Estrutura do Barramento (63 Bits Úteis + 1 Bit Guarda)

| Posição | Campo | Tamanho | Intervalo / Mapeamento |
| :---: | :--- | :---: | :--- |
| `63` | **Sign Guard** | **1 bit** | **`0` fixo** (garante inteiro positivo universal) |
| `62..57` | **Header / User Space** | **6 bits** | `0` a `63` (ID de microsserviço, nó ou região) |
| `56..53` | **Século** | **4 bits** | `Z` (2000) a `P` (3400) + exceção `Y` (1900–1999) |
| `52..46` | **Ano** | **7 bits** | `00` a `99` |
| `45..42` | **Mês** | **4 bits** | `A` (Jan) a `M` (Dez) — alfabeto limpo sem `I`/`O` |
| `41..37` | **Dia** | **5 bits** | `1–24` (`A–Z`) e `25–31` (`5–1`) |
| `36..32` | **Hora (UTC)** | **5 bits** | `00` (`Z`) a `23` (`Y`) |
| `31..26` | **Minuto** | **6 bits** | `00` a `59` |
| `25..20` | **Segundo** | **6 bits** | `00` a `59` |
| `19..0` | **Microssegundos** | **20 bits** | `000000` a `999999` |

---

## 🧪 Executar Testes (Dart)

```powershell
cd dart
dart pub get
dart test
```

* 🏠 **Portfólio Central:** `https://github.io`

---

## 🇺🇸 English Overview

**JEC-63 SuperEnterprise** is a **63-bit sign-safe** evolution of the **Julia Epoch Compact** bit-packing specification for **Dart** and **Solidity (EVM)**. By locking **Bit 63 to `0`** and allocating **6 bits (`0–63`)** to the User Space header, packed timestamps remain strictly positive across signed (`Dart int`, `PostgreSQL BIGINT`, `Java long`) and unsigned (`Solidity uint64`) environments with identical binary sort order.
