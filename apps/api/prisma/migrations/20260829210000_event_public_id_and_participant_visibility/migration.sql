-- AlterTable
ALTER TABLE "Event" ADD COLUMN "publicId" TEXT;
ALTER TABLE "Event" ADD COLUMN "showPublicParticipantList" BOOLEAN NOT NULL DEFAULT true;

UPDATE "Event" SET "publicId" = gen_random_uuid()::text WHERE "publicId" IS NULL;

ALTER TABLE "Event" ALTER COLUMN "publicId" SET NOT NULL;

CREATE UNIQUE INDEX "Event_publicId_key" ON "Event"("publicId");

-- AlterTable
ALTER TABLE "Registration" ADD COLUMN "showNamePublicly" BOOLEAN NOT NULL DEFAULT false;
