-- CreateEnum
CREATE TYPE "KycStatus" AS ENUM ('NOT_STARTED', 'PENDING', 'APPROVED', 'REJECTED');

-- CreateEnum
CREATE TYPE "RiskLevel" AS ENUM ('LOW', 'MEDIUM', 'HIGH', 'BLOCKED');

-- CreateEnum
CREATE TYPE "UserStatus" AS ENUM ('ACTIVE', 'SUSPENDED', 'CLOSED');

-- CreateEnum
CREATE TYPE "AssetStatus" AS ENUM ('ENABLED', 'DISABLED');

-- CreateEnum
CREATE TYPE "ChainStatus" AS ENUM ('ENABLED', 'DISABLED', 'DEGRADED');

-- CreateEnum
CREATE TYPE "ChainAssetStatus" AS ENUM ('ENABLED', 'DEPOSITS_DISABLED', 'WITHDRAWALS_DISABLED', 'DISABLED');

-- CreateEnum
CREATE TYPE "AccountStatus" AS ENUM ('ACTIVE', 'FROZEN', 'CLOSED');

-- CreateEnum
CREATE TYPE "LedgerDirection" AS ENUM ('DEBIT', 'CREDIT');

-- CreateEnum
CREATE TYPE "LedgerEntryType" AS ENUM ('DEPOSIT_CREDIT', 'WITHDRAWAL_RESERVE', 'WITHDRAWAL_FINALIZE', 'WITHDRAWAL_RELEASE', 'FEE_DEBIT', 'ADJUSTMENT');

-- CreateEnum
CREATE TYPE "DepositAddressStatus" AS ENUM ('ACTIVE', 'DISABLED');

-- CreateEnum
CREATE TYPE "ChainTxStatus" AS ENUM ('OBSERVED', 'CONFIRMING', 'CONFIRMED', 'FAILED', 'REORGED');

-- CreateEnum
CREATE TYPE "DepositStatus" AS ENUM ('DETECTED', 'PENDING_CONFIRMATIONS', 'PENDING_RISK_SCREENING', 'UNDER_REVIEW', 'CREDITED', 'REJECTED', 'CHAIN_REORGED');

-- CreateEnum
CREATE TYPE "WithdrawalStatus" AS ENUM ('REQUESTED', 'POLICY_CHECKED', 'FUNDS_RESERVED', 'UNDER_REVIEW', 'APPROVED', 'SIGNED', 'BROADCASTED', 'CONFIRMING', 'CONFIRMED', 'FAILED', 'REJECTED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "RiskSubjectType" AS ENUM ('USER', 'DEPOSIT', 'WITHDRAWAL', 'ADDRESS', 'TRANSACTION');

-- CreateEnum
CREATE TYPE "ComplianceCaseStatus" AS ENUM ('OPEN', 'APPROVED', 'REJECTED', 'CLOSED');

-- CreateEnum
CREATE TYPE "OutboxStatus" AS ENUM ('PENDING', 'PUBLISHED', 'FAILED');

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL,
    "email" TEXT NOT NULL,
    "phone_number" TEXT,
    "secondary_phone_number" TEXT,
    "kyc_status" "KycStatus" NOT NULL DEFAULT 'NOT_STARTED',
    "risk_level" "RiskLevel" NOT NULL DEFAULT 'LOW',
    "status" "UserStatus" NOT NULL DEFAULT 'ACTIVE',
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "assets" (
    "id" UUID NOT NULL,
    "symbol" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "canonical_decimals" INTEGER NOT NULL,
    "status" "AssetStatus" NOT NULL DEFAULT 'ENABLED',
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "assets_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "chains" (
    "id" UUID NOT NULL,
    "chain_key" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "confirmation_threshold" INTEGER NOT NULL,
    "status" "ChainStatus" NOT NULL DEFAULT 'ENABLED',
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "chains_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "chain_assets" (
    "id" UUID NOT NULL,
    "asset_id" UUID NOT NULL,
    "chain_id" UUID NOT NULL,
    "contract_address" TEXT,
    "on_chain_decimals" INTEGER NOT NULL,
    "is_native_asset" BOOLEAN NOT NULL DEFAULT false,
    "status" "ChainAssetStatus" NOT NULL DEFAULT 'ENABLED',
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "chain_assets_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "accounts" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "asset_id" UUID NOT NULL,
    "available_balance_raw" DECIMAL(78,0) NOT NULL DEFAULT 0,
    "reserved_balance_raw" DECIMAL(78,0) NOT NULL DEFAULT 0,
    "status" "AccountStatus" NOT NULL DEFAULT 'ACTIVE',
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "accounts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ledger_entries" (
    "id" UUID NOT NULL,
    "account_id" UUID NOT NULL,
    "asset_id" UUID NOT NULL,
    "amount_raw" DECIMAL(78,0) NOT NULL,
    "direction" "LedgerDirection" NOT NULL,
    "type" "LedgerEntryType" NOT NULL,
    "reference_type" TEXT NOT NULL,
    "reference_id" TEXT NOT NULL,
    "idempotency_key" TEXT NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ledger_entries_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "deposit_addresses" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "chain_id" UUID NOT NULL,
    "address" TEXT NOT NULL,
    "key_reference" TEXT NOT NULL,
    "status" "DepositAddressStatus" NOT NULL DEFAULT 'ACTIVE',
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "deposit_addresses_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "chain_blocks" (
    "id" UUID NOT NULL,
    "chain_id" UUID NOT NULL,
    "block_number" BIGINT NOT NULL,
    "block_hash" TEXT NOT NULL,
    "parent_hash" TEXT NOT NULL,
    "processed_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "chain_blocks_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "blockchain_transactions" (
    "id" UUID NOT NULL,
    "chain_id" UUID NOT NULL,
    "block_id" UUID,
    "tx_hash" TEXT NOT NULL,
    "block_number" BIGINT,
    "block_hash" TEXT,
    "from_address" TEXT NOT NULL,
    "to_address" TEXT,
    "status" "ChainTxStatus" NOT NULL DEFAULT 'OBSERVED',
    "confirmations" INTEGER NOT NULL DEFAULT 0,
    "observed_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "blockchain_transactions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "observed_transfers" (
    "id" UUID NOT NULL,
    "chain_transaction_id" UUID NOT NULL,
    "chain_asset_id" UUID NOT NULL,
    "log_index" INTEGER NOT NULL,
    "from_address" TEXT NOT NULL,
    "to_address" TEXT NOT NULL,
    "amount_raw" DECIMAL(78,0) NOT NULL,
    "detected_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "observed_transfers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "deposits" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "account_id" UUID NOT NULL,
    "observed_transfer_id" UUID NOT NULL,
    "chain_asset_id" UUID NOT NULL,
    "amount_raw" DECIMAL(78,0) NOT NULL,
    "confirmations" INTEGER NOT NULL DEFAULT 0,
    "status" "DepositStatus" NOT NULL DEFAULT 'DETECTED',
    "rejection_reason" TEXT,
    "risk_assessment_id" UUID,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,
    "credited_at" TIMESTAMP(3),

    CONSTRAINT "deposits_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "withdrawals" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "account_id" UUID NOT NULL,
    "chain_asset_id" UUID NOT NULL,
    "destination_address" TEXT NOT NULL,
    "amount_raw" DECIMAL(78,0) NOT NULL,
    "network_fee_raw" DECIMAL(78,0) NOT NULL DEFAULT 0,
    "status" "WithdrawalStatus" NOT NULL DEFAULT 'REQUESTED',
    "tx_hash" TEXT,
    "idempotency_key" TEXT NOT NULL,
    "chain_transaction_id" UUID,
    "risk_assessment_id" UUID,
    "failure_reason" TEXT,
    "rejection_reason" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,
    "confirmed_at" TIMESTAMP(3),

    CONSTRAINT "withdrawals_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "risk_assessments" (
    "id" UUID NOT NULL,
    "subject_type" "RiskSubjectType" NOT NULL,
    "subject_id" TEXT NOT NULL,
    "risk_level" "RiskLevel" NOT NULL,
    "score" INTEGER NOT NULL,
    "reason" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "risk_assessments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "compliance_cases" (
    "id" UUID NOT NULL,
    "risk_assessment_id" UUID,
    "subject_type" "RiskSubjectType" NOT NULL,
    "subject_id" TEXT NOT NULL,
    "status" "ComplianceCaseStatus" NOT NULL DEFAULT 'OPEN',
    "reason" TEXT NOT NULL,
    "decision" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,
    "decided_at" TIMESTAMP(3),

    CONSTRAINT "compliance_cases_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "outbox_events" (
    "id" UUID NOT NULL,
    "aggregate_type" TEXT NOT NULL,
    "aggregate_id" TEXT NOT NULL,
    "event_type" TEXT NOT NULL,
    "event_version" INTEGER NOT NULL,
    "payload" JSONB NOT NULL,
    "status" "OutboxStatus" NOT NULL DEFAULT 'PENDING',
    "attempt_count" INTEGER NOT NULL DEFAULT 0,
    "failure_reason" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "published_at" TIMESTAMP(3),

    CONSTRAINT "outbox_events_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "assets_symbol_key" ON "assets"("symbol");

-- CreateIndex
CREATE UNIQUE INDEX "chains_chain_key_key" ON "chains"("chain_key");

-- CreateIndex
CREATE INDEX "chain_assets_chain_id_status_idx" ON "chain_assets"("chain_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "chain_assets_chain_id_asset_id_key" ON "chain_assets"("chain_id", "asset_id");

-- CreateIndex
CREATE UNIQUE INDEX "chain_assets_chain_id_contract_address_key" ON "chain_assets"("chain_id", "contract_address");

-- CreateIndex
CREATE INDEX "accounts_asset_id_idx" ON "accounts"("asset_id");

-- CreateIndex
CREATE UNIQUE INDEX "accounts_user_id_asset_id_key" ON "accounts"("user_id", "asset_id");

-- CreateIndex
CREATE UNIQUE INDEX "ledger_entries_idempotency_key_key" ON "ledger_entries"("idempotency_key");

-- CreateIndex
CREATE INDEX "ledger_entries_reference_type_reference_id_idx" ON "ledger_entries"("reference_type", "reference_id");

-- CreateIndex
CREATE INDEX "ledger_entries_account_id_created_at_idx" ON "ledger_entries"("account_id", "created_at");

-- CreateIndex
CREATE UNIQUE INDEX "ledger_entries_account_id_type_reference_id_key" ON "ledger_entries"("account_id", "type", "reference_id");

-- CreateIndex
CREATE INDEX "deposit_addresses_user_id_chain_id_idx" ON "deposit_addresses"("user_id", "chain_id");

-- CreateIndex
CREATE UNIQUE INDEX "deposit_addresses_chain_id_address_key" ON "deposit_addresses"("chain_id", "address");

-- CreateIndex
CREATE INDEX "chain_blocks_chain_id_processed_at_idx" ON "chain_blocks"("chain_id", "processed_at");

-- CreateIndex
CREATE UNIQUE INDEX "chain_blocks_chain_id_block_number_key" ON "chain_blocks"("chain_id", "block_number");

-- CreateIndex
CREATE UNIQUE INDEX "chain_blocks_chain_id_block_hash_key" ON "chain_blocks"("chain_id", "block_hash");

-- CreateIndex
CREATE INDEX "blockchain_transactions_chain_id_status_idx" ON "blockchain_transactions"("chain_id", "status");

-- CreateIndex
CREATE INDEX "blockchain_transactions_block_id_idx" ON "blockchain_transactions"("block_id");

-- CreateIndex
CREATE UNIQUE INDEX "blockchain_transactions_chain_id_tx_hash_key" ON "blockchain_transactions"("chain_id", "tx_hash");

-- CreateIndex
CREATE INDEX "observed_transfers_chain_asset_id_idx" ON "observed_transfers"("chain_asset_id");

-- CreateIndex
CREATE INDEX "observed_transfers_to_address_idx" ON "observed_transfers"("to_address");

-- CreateIndex
CREATE UNIQUE INDEX "observed_transfers_chain_transaction_id_log_index_key" ON "observed_transfers"("chain_transaction_id", "log_index");

-- CreateIndex
CREATE UNIQUE INDEX "deposits_observed_transfer_id_key" ON "deposits"("observed_transfer_id");

-- CreateIndex
CREATE UNIQUE INDEX "deposits_risk_assessment_id_key" ON "deposits"("risk_assessment_id");

-- CreateIndex
CREATE INDEX "deposits_user_id_status_idx" ON "deposits"("user_id", "status");

-- CreateIndex
CREATE INDEX "deposits_account_id_idx" ON "deposits"("account_id");

-- CreateIndex
CREATE INDEX "deposits_chain_asset_id_idx" ON "deposits"("chain_asset_id");

-- CreateIndex
CREATE UNIQUE INDEX "withdrawals_risk_assessment_id_key" ON "withdrawals"("risk_assessment_id");

-- CreateIndex
CREATE INDEX "withdrawals_user_id_status_idx" ON "withdrawals"("user_id", "status");

-- CreateIndex
CREATE INDEX "withdrawals_account_id_idx" ON "withdrawals"("account_id");

-- CreateIndex
CREATE INDEX "withdrawals_chain_transaction_id_idx" ON "withdrawals"("chain_transaction_id");

-- CreateIndex
CREATE UNIQUE INDEX "withdrawals_user_id_idempotency_key_key" ON "withdrawals"("user_id", "idempotency_key");

-- CreateIndex
CREATE UNIQUE INDEX "withdrawals_chain_asset_id_tx_hash_key" ON "withdrawals"("chain_asset_id", "tx_hash");

-- CreateIndex
CREATE INDEX "risk_assessments_subject_type_subject_id_idx" ON "risk_assessments"("subject_type", "subject_id");

-- CreateIndex
CREATE INDEX "risk_assessments_risk_level_idx" ON "risk_assessments"("risk_level");

-- CreateIndex
CREATE UNIQUE INDEX "compliance_cases_risk_assessment_id_key" ON "compliance_cases"("risk_assessment_id");

-- CreateIndex
CREATE INDEX "compliance_cases_subject_type_subject_id_idx" ON "compliance_cases"("subject_type", "subject_id");

-- CreateIndex
CREATE INDEX "compliance_cases_status_idx" ON "compliance_cases"("status");

-- CreateIndex
CREATE INDEX "outbox_events_status_created_at_idx" ON "outbox_events"("status", "created_at");

-- CreateIndex
CREATE INDEX "outbox_events_aggregate_type_aggregate_id_idx" ON "outbox_events"("aggregate_type", "aggregate_id");

-- AddForeignKey
ALTER TABLE "chain_assets" ADD CONSTRAINT "chain_assets_asset_id_fkey" FOREIGN KEY ("asset_id") REFERENCES "assets"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "chain_assets" ADD CONSTRAINT "chain_assets_chain_id_fkey" FOREIGN KEY ("chain_id") REFERENCES "chains"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "accounts" ADD CONSTRAINT "accounts_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "accounts" ADD CONSTRAINT "accounts_asset_id_fkey" FOREIGN KEY ("asset_id") REFERENCES "assets"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ledger_entries" ADD CONSTRAINT "ledger_entries_account_id_fkey" FOREIGN KEY ("account_id") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ledger_entries" ADD CONSTRAINT "ledger_entries_asset_id_fkey" FOREIGN KEY ("asset_id") REFERENCES "assets"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "deposit_addresses" ADD CONSTRAINT "deposit_addresses_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "deposit_addresses" ADD CONSTRAINT "deposit_addresses_chain_id_fkey" FOREIGN KEY ("chain_id") REFERENCES "chains"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "chain_blocks" ADD CONSTRAINT "chain_blocks_chain_id_fkey" FOREIGN KEY ("chain_id") REFERENCES "chains"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "blockchain_transactions" ADD CONSTRAINT "blockchain_transactions_chain_id_fkey" FOREIGN KEY ("chain_id") REFERENCES "chains"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "blockchain_transactions" ADD CONSTRAINT "blockchain_transactions_block_id_fkey" FOREIGN KEY ("block_id") REFERENCES "chain_blocks"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "observed_transfers" ADD CONSTRAINT "observed_transfers_chain_transaction_id_fkey" FOREIGN KEY ("chain_transaction_id") REFERENCES "blockchain_transactions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "observed_transfers" ADD CONSTRAINT "observed_transfers_chain_asset_id_fkey" FOREIGN KEY ("chain_asset_id") REFERENCES "chain_assets"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "deposits" ADD CONSTRAINT "deposits_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "deposits" ADD CONSTRAINT "deposits_account_id_fkey" FOREIGN KEY ("account_id") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "deposits" ADD CONSTRAINT "deposits_observed_transfer_id_fkey" FOREIGN KEY ("observed_transfer_id") REFERENCES "observed_transfers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "deposits" ADD CONSTRAINT "deposits_chain_asset_id_fkey" FOREIGN KEY ("chain_asset_id") REFERENCES "chain_assets"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "deposits" ADD CONSTRAINT "deposits_risk_assessment_id_fkey" FOREIGN KEY ("risk_assessment_id") REFERENCES "risk_assessments"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "withdrawals" ADD CONSTRAINT "withdrawals_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "withdrawals" ADD CONSTRAINT "withdrawals_account_id_fkey" FOREIGN KEY ("account_id") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "withdrawals" ADD CONSTRAINT "withdrawals_chain_asset_id_fkey" FOREIGN KEY ("chain_asset_id") REFERENCES "chain_assets"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "withdrawals" ADD CONSTRAINT "withdrawals_chain_transaction_id_fkey" FOREIGN KEY ("chain_transaction_id") REFERENCES "blockchain_transactions"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "withdrawals" ADD CONSTRAINT "withdrawals_risk_assessment_id_fkey" FOREIGN KEY ("risk_assessment_id") REFERENCES "risk_assessments"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "compliance_cases" ADD CONSTRAINT "compliance_cases_risk_assessment_id_fkey" FOREIGN KEY ("risk_assessment_id") REFERENCES "risk_assessments"("id") ON DELETE SET NULL ON UPDATE CASCADE;

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ---------------------------------------------------------------------
-- Assets
-- ---------------------------------------------------------------------

INSERT INTO "assets" (
    "id",
    "symbol",
    "name",
    "canonical_decimals",
    "status",
    "created_at",
    "updated_at"
)
VALUES
    (
        gen_random_uuid(),
        'ETH',
        'Ether',
        18,
        'ENABLED',
        now(),
        now()
    ),
    (
        gen_random_uuid(),
        'USDC',
        'USD Coin',
        6,
        'ENABLED',
        now(),
        now()
    ),
    (
        gen_random_uuid(),
        'USDT',
        'Tether USD',
        6,
        'ENABLED',
        now(),
        now()
    ),
    (
        gen_random_uuid(),
        'BTC',
        'Bitcoin',
        8,
        'ENABLED',
        now(),
        now()
    )
    ON CONFLICT ("symbol") DO UPDATE
                                  SET
                                      "name" = EXCLUDED."name",
                                  "canonical_decimals" = EXCLUDED."canonical_decimals",
                                  "status" = EXCLUDED."status",
                                  "updated_at" = now();

-- ---------------------------------------------------------------------
-- Chains
-- ---------------------------------------------------------------------

INSERT INTO "chains" (
    "id",
    "chain_key",
    "name",
    "confirmation_threshold",
    "status",
    "created_at",
    "updated_at"
)
VALUES
    (
        gen_random_uuid(),
        'LOCAL_ETH',
        'Local Ethereum',
        3,
        'ENABLED',
        now(),
        now()
    ),
    (
        gen_random_uuid(),
        'SEPOLIA',
        'Ethereum Sepolia',
        12,
        'ENABLED',
        now(),
        now()
    ),
    (
        gen_random_uuid(),
        'ETHEREUM_MAINNET',
        'Ethereum Mainnet',
        12,
        'DISABLED',
        now(),
        now()
    ),
    (
        gen_random_uuid(),
        'BITCOIN_REGTEST',
        'Bitcoin Regtest',
        6,
        'DISABLED',
        now(),
        now()
    )
    ON CONFLICT ("chain_key") DO UPDATE
                                     SET
                                         "name" = EXCLUDED."name",
                                     "confirmation_threshold" = EXCLUDED."confirmation_threshold",
                                     "status" = EXCLUDED."status",
                                     "updated_at" = now();

-- ---------------------------------------------------------------------
-- Chain assets: LOCAL_ETH
-- ---------------------------------------------------------------------

INSERT INTO "chain_assets" (
    "id",
    "asset_id",
    "chain_id",
    "contract_address",
    "on_chain_decimals",
    "is_native_asset",
    "status",
    "created_at",
    "updated_at"
)
SELECT
    gen_random_uuid(),
    a."id",
    c."id",
    NULL,
    18,
    true,
    'ENABLED',
    now(),
    now()
FROM "assets" a
         JOIN "chains" c ON c."chain_key" = 'LOCAL_ETH'
WHERE a."symbol" = 'ETH'
    ON CONFLICT ("chain_id", "asset_id") DO UPDATE
                                                SET
                                                    "contract_address" = EXCLUDED."contract_address",
                                                "on_chain_decimals" = EXCLUDED."on_chain_decimals",
                                                "is_native_asset" = EXCLUDED."is_native_asset",
                                                "status" = EXCLUDED."status",
                                                "updated_at" = now();

INSERT INTO "chain_assets" (
    "id",
    "asset_id",
    "chain_id",
    "contract_address",
    "on_chain_decimals",
    "is_native_asset",
    "status",
    "created_at",
    "updated_at"
)
SELECT
    gen_random_uuid(),
    a."id",
    c."id",
    '0x0000000000000000000000000000000000000001',
    6,
    false,
    'ENABLED',
    now(),
    now()
FROM "assets" a
         JOIN "chains" c ON c."chain_key" = 'LOCAL_ETH'
WHERE a."symbol" = 'USDC'
    ON CONFLICT ("chain_id", "asset_id") DO UPDATE
                                                SET
                                                    "contract_address" = EXCLUDED."contract_address",
                                                "on_chain_decimals" = EXCLUDED."on_chain_decimals",
                                                "is_native_asset" = EXCLUDED."is_native_asset",
                                                "status" = EXCLUDED."status",
                                                "updated_at" = now();

INSERT INTO "chain_assets" (
    "id",
    "asset_id",
    "chain_id",
    "contract_address",
    "on_chain_decimals",
    "is_native_asset",
    "status",
    "created_at",
    "updated_at"
)
SELECT
    gen_random_uuid(),
    a."id",
    c."id",
    '0x0000000000000000000000000000000000000002',
    6,
    false,
    'ENABLED',
    now(),
    now()
FROM "assets" a
         JOIN "chains" c ON c."chain_key" = 'LOCAL_ETH'
WHERE a."symbol" = 'USDT'
    ON CONFLICT ("chain_id", "asset_id") DO UPDATE
                                                SET
                                                    "contract_address" = EXCLUDED."contract_address",
                                                "on_chain_decimals" = EXCLUDED."on_chain_decimals",
                                                "is_native_asset" = EXCLUDED."is_native_asset",
                                                "status" = EXCLUDED."status",
                                                "updated_at" = now();

-- ---------------------------------------------------------------------
-- Chain assets: SEPOLIA
-- ---------------------------------------------------------------------

INSERT INTO "chain_assets" (
    "id",
    "asset_id",
    "chain_id",
    "contract_address",
    "on_chain_decimals",
    "is_native_asset",
    "status",
    "created_at",
    "updated_at"
)
SELECT
    gen_random_uuid(),
    a."id",
    c."id",
    NULL,
    18,
    true,
    'ENABLED',
    now(),
    now()
FROM "assets" a
         JOIN "chains" c ON c."chain_key" = 'SEPOLIA'
WHERE a."symbol" = 'ETH'
    ON CONFLICT ("chain_id", "asset_id") DO UPDATE
                                                SET
                                                    "contract_address" = EXCLUDED."contract_address",
                                                "on_chain_decimals" = EXCLUDED."on_chain_decimals",
                                                "is_native_asset" = EXCLUDED."is_native_asset",
                                                "status" = EXCLUDED."status",
                                                "updated_at" = now();

INSERT INTO "chain_assets" (
    "id",
    "asset_id",
    "chain_id",
    "contract_address",
    "on_chain_decimals",
    "is_native_asset",
    "status",
    "created_at",
    "updated_at"
)
SELECT
    gen_random_uuid(),
    a."id",
    c."id",
    '0x0000000000000000000000000000000000000003',
    6,
    false,
    'DEPOSITS_DISABLED',
    now(),
    now()
FROM "assets" a
         JOIN "chains" c ON c."chain_key" = 'SEPOLIA'
WHERE a."symbol" = 'USDC'
    ON CONFLICT ("chain_id", "asset_id") DO UPDATE
                                                SET
                                                    "contract_address" = EXCLUDED."contract_address",
                                                "on_chain_decimals" = EXCLUDED."on_chain_decimals",
                                                "is_native_asset" = EXCLUDED."is_native_asset",
                                                "status" = EXCLUDED."status",
                                                "updated_at" = now();

-- ---------------------------------------------------------------------
-- Chain assets: ETHEREUM_MAINNET
-- ---------------------------------------------------------------------

INSERT INTO "chain_assets" (
    "id",
    "asset_id",
    "chain_id",
    "contract_address",
    "on_chain_decimals",
    "is_native_asset",
    "status",
    "created_at",
    "updated_at"
)
SELECT
    gen_random_uuid(),
    a."id",
    c."id",
    NULL,
    18,
    true,
    'DISABLED',
    now(),
    now()
FROM "assets" a
         JOIN "chains" c ON c."chain_key" = 'ETHEREUM_MAINNET'
WHERE a."symbol" = 'ETH'
    ON CONFLICT ("chain_id", "asset_id") DO UPDATE
                                                SET
                                                    "contract_address" = EXCLUDED."contract_address",
                                                "on_chain_decimals" = EXCLUDED."on_chain_decimals",
                                                "is_native_asset" = EXCLUDED."is_native_asset",
                                                "status" = EXCLUDED."status",
                                                "updated_at" = now();

INSERT INTO "chain_assets" (
    "id",
    "asset_id",
    "chain_id",
    "contract_address",
    "on_chain_decimals",
    "is_native_asset",
    "status",
    "created_at",
    "updated_at"
)
SELECT
    gen_random_uuid(),
    a."id",
    c."id",
    '0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48',
    6,
    false,
    'DISABLED',
    now(),
    now()
FROM "assets" a
         JOIN "chains" c ON c."chain_key" = 'ETHEREUM_MAINNET'
WHERE a."symbol" = 'USDC'
    ON CONFLICT ("chain_id", "asset_id") DO UPDATE
                                                SET
                                                    "contract_address" = EXCLUDED."contract_address",
                                                "on_chain_decimals" = EXCLUDED."on_chain_decimals",
                                                "is_native_asset" = EXCLUDED."is_native_asset",
                                                "status" = EXCLUDED."status",
                                                "updated_at" = now();

INSERT INTO "chain_assets" (
    "id",
    "asset_id",
    "chain_id",
    "contract_address",
    "on_chain_decimals",
    "is_native_asset",
    "status",
    "created_at",
    "updated_at"
)
SELECT
    gen_random_uuid(),
    a."id",
    c."id",
    '0xdAC17F958D2ee523a2206206994597C13D831ec7',
    6,
    false,
    'DISABLED',
    now(),
    now()
FROM "assets" a
         JOIN "chains" c ON c."chain_key" = 'ETHEREUM_MAINNET'
WHERE a."symbol" = 'USDT'
    ON CONFLICT ("chain_id", "asset_id") DO UPDATE
                                                SET
                                                    "contract_address" = EXCLUDED."contract_address",
                                                "on_chain_decimals" = EXCLUDED."on_chain_decimals",
                                                "is_native_asset" = EXCLUDED."is_native_asset",
                                                "status" = EXCLUDED."status",
                                                "updated_at" = now();

-- ---------------------------------------------------------------------
-- Chain assets: BITCOIN_REGTEST
-- ---------------------------------------------------------------------

INSERT INTO "chain_assets" (
    "id",
    "asset_id",
    "chain_id",
    "contract_address",
    "on_chain_decimals",
    "is_native_asset",
    "status",
    "created_at",
    "updated_at"
)
SELECT
    gen_random_uuid(),
    a."id",
    c."id",
    NULL,
    8,
    true,
    'DISABLED',
    now(),
    now()
FROM "assets" a
         JOIN "chains" c ON c."chain_key" = 'BITCOIN_REGTEST'
WHERE a."symbol" = 'BTC'
    ON CONFLICT ("chain_id", "asset_id") DO UPDATE
                                                SET
                                                    "contract_address" = EXCLUDED."contract_address",
                                                "on_chain_decimals" = EXCLUDED."on_chain_decimals",
                                                "is_native_asset" = EXCLUDED."is_native_asset",
                                                "status" = EXCLUDED."status",
                                                "updated_at" = now();