# Cryptowits

Cryptowits is a custodial crypto processor built as a portfolio-grade backend system to simulate how modern financial infrastructure handles digital asset deposits, withdrawals, balances, ledger entries, risk checks, and blockchain transaction processing.

The project models the core flows of a crypto platform where users can receive assets through generated deposit addresses, hold balances in custodial accounts, request withdrawals to external wallets, and go through risk and compliance checks before funds are credited or released. Instead of treating balances as simple numbers, Cryptowits uses a ledger-oriented design where every balance-changing operation is represented through auditable entries, idempotent commands, and explicit transaction states.

The goal of Cryptowits is not to act as a real financial institution, but to demonstrate backend engineering concepts used in demanding environments: domain-driven design, event-driven architecture, clean boundaries between domain and infrastructure, blockchain adapters, custody abstractions, outbox messaging, idempotency, risk screening, and reliable state transitions.

Cryptowits is designed to help explore the technical challenges behind crypto payment processors, including deposit detection, confirmation tracking, withdrawal orchestration, hot/cold custody abstractions, compliance review flows, and immutable accounting records.
