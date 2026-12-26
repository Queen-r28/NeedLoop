BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "help_request" (
    "id" bigserial PRIMARY KEY,
    "roomId" bigint NOT NULL,
    "authorId" bigint NOT NULL,
    "authorName" text NOT NULL,
    "title" text NOT NULL,
    "locationHint" text,
    "category" text NOT NULL DEFAULT 'other'::text,
    "urgency" text NOT NULL DEFAULT 'normal'::text,
    "status" text NOT NULL DEFAULT 'open'::text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "help_request_room_created_idx" ON "help_request" USING btree ("roomId", "createdAt");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "help_request"
    ADD CONSTRAINT "help_request_fk_0"
    FOREIGN KEY("roomId")
    REFERENCES "room"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "help_request"
    ADD CONSTRAINT "help_request_fk_1"
    FOREIGN KEY("authorId")
    REFERENCES "participant"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR needloop
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('needloop', '20261225115541317-feature2-help-requests', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225115541317-feature2-help-requests', "timestamp" = now();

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
