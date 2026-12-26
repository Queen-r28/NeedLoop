BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "borrow_item" (
    "id" bigserial PRIMARY KEY,
    "ownerUserId" uuid NOT NULL,
    "ownerName" text NOT NULL,
    "borrowerName" text NOT NULL,
    "borrowerUserId" uuid,
    "borrowerEmail" text,
    "itemName" text NOT NULL,
    "costRupees" double precision NOT NULL,
    "requiresReturn" boolean NOT NULL,
    "status" text NOT NULL DEFAULT 'borrowed'::text,
    "notes" text,
    "roomId" bigint,
    "borrowedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "returnedAt" timestamp without time zone,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "borrow_item_owner_idx" ON "borrow_item" USING btree ("ownerUserId", "borrowedAt");
CREATE INDEX "borrow_item_borrower_user_idx" ON "borrow_item" USING btree ("borrowerUserId");
CREATE INDEX "borrow_item_borrower_email_idx" ON "borrow_item" USING btree ("borrowerEmail");
CREATE INDEX "borrow_item_room_idx" ON "borrow_item" USING btree ("roomId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "borrow_item"
    ADD CONSTRAINT "borrow_item_fk_0"
    FOREIGN KEY("roomId")
    REFERENCES "room"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR needloop
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('needloop', '20261226092837765-borrow-activity-ledger', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261226092837765-borrow-activity-ledger', "timestamp" = now();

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
