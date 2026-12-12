-- AlterTable
ALTER TABLE "Store" ADD COLUMN "mpUserId" TEXT;
ALTER TABLE "Store" ADD COLUMN "mpPublicKey" TEXT;
ALTER TABLE "Store" ADD COLUMN "mpAccessToken" TEXT;
ALTER TABLE "Store" ADD COLUMN "mpRefreshToken" TEXT;
ALTER TABLE "Store" ADD COLUMN "mpTokenExpiresAt" TIMESTAMP(3);
ALTER TABLE "Store" ADD COLUMN "mpConnectedAt" TIMESTAMP(3);
