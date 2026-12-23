BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "glare_report" (
    "id" bigserial PRIMARY KEY,
    "latitude" double precision NOT NULL,
    "longitude" double precision NOT NULL,
    "seconds" double precision NOT NULL,
    "seenAt" timestamp without time zone NOT NULL,
    "replay" boolean NOT NULL
);

-- Indexes
CREATE INDEX "glare_report_place_idx" ON "glare_report" USING btree ("latitude", "longitude", "seenAt");


--
-- MIGRATION VERSION FOR nighteye
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('nighteye', '20261222182033044', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261222182033044', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
