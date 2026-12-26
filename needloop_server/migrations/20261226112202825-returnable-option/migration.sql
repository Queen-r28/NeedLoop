BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "borrow_item" ADD COLUMN "isReturnable" boolean NOT NULL DEFAULT true;
ALTER TABLE "borrow_item" ADD COLUMN "nonReturnableConfirmedAt" timestamp without time zone;

--
-- MIGRATION VERSION FOR needloop
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('needloop', '20261226112202825-returnable-option', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261226112202825-returnable-option', "timestamp" = now();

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
