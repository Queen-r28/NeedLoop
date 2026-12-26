BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "help_request" ADD COLUMN "claimedByParticipantId" bigint;
ALTER TABLE "help_request" ADD COLUMN "claimedByNickname" text;
ALTER TABLE "help_request" ADD COLUMN "claimedAt" timestamp without time zone;
ALTER TABLE "help_request" ADD COLUMN "resolvedAt" timestamp without time zone;
ALTER TABLE "help_request" ADD COLUMN "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "help_request"
    ADD CONSTRAINT "help_request_fk_2"
    FOREIGN KEY("claimedByParticipantId")
    REFERENCES "participant"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;

--
-- MIGRATION VERSION FOR needloop
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('needloop', '20261225115849583-feature3-claim-resolve', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225115849583-feature3-claim-resolve', "timestamp" = now();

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
