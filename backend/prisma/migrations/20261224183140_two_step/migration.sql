-- CreateTable
CREATE TABLE "TwoStep" (
    "userId" UUID NOT NULL,
    "secret" TEXT NOT NULL,
    "enabledAt" TIMESTAMP(3),
    "lastStep" INTEGER NOT NULL DEFAULT 0,
    "backupHashes" TEXT[] DEFAULT ARRAY[]::TEXT[],

    CONSTRAINT "TwoStep_pkey" PRIMARY KEY ("userId")
);

-- AddForeignKey
ALTER TABLE "TwoStep" ADD CONSTRAINT "TwoStep_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
