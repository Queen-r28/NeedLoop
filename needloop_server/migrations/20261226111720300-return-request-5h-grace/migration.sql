BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "borrow_item" ADD COLUMN "returnRequestedAt" timestamp without time zone;

--
-- MIGRATION VERSION FOR needloop
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('needloop', '20261226111720300-return-request-5h-grace', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261226111720300-return-request-5h-grace', "timestamp" = now();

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
