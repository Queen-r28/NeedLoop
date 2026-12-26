BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "borrow_item" ADD COLUMN "dueAt" timestamp without time zone;
ALTER TABLE "borrow_item" ADD COLUMN "chargedAmountRupees" double precision;
ALTER TABLE "borrow_item" ADD COLUMN "chargedAt" timestamp without time zone;
ALTER TABLE "borrow_item" ADD COLUMN "settledAt" timestamp without time zone;
CREATE INDEX "borrow_item_due_idx" ON "borrow_item" USING btree ("status", "dueAt");
--
-- ACTION CREATE TABLE
--
CREATE TABLE "user_account_charge" (
    "id" bigserial PRIMARY KEY,
    "borrowItemId" bigint NOT NULL,
    "debtorUserId" uuid,
    "debtorEmail" text,
    "debtorName" text NOT NULL,
    "ownerUserId" uuid NOT NULL,
    "ownerName" text NOT NULL,
    "itemName" text NOT NULL,
    "amountRupees" double precision NOT NULL,
    "reason" text NOT NULL,
    "isSettled" boolean NOT NULL DEFAULT false,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "settledAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "charge_borrow_item_unique_idx" ON "user_account_charge" USING btree ("borrowItemId");
CREATE INDEX "charge_debtor_user_idx" ON "user_account_charge" USING btree ("debtorUserId");
CREATE INDEX "charge_debtor_email_idx" ON "user_account_charge" USING btree ("debtorEmail");
CREATE INDEX "charge_owner_user_idx" ON "user_account_charge" USING btree ("ownerUserId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "user_account_charge"
    ADD CONSTRAINT "user_account_charge_fk_0"
    FOREIGN KEY("borrowItemId")
    REFERENCES "borrow_item"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR needloop
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('needloop', '20261226110911631-auto-account-charges', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261226110911631-auto-account-charges', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
