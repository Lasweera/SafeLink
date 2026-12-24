-- CreateTable
CREATE TABLE "PushDevice" (
    "sessionId" UUID NOT NULL,
    "token" TEXT NOT NULL,
    "language" TEXT NOT NULL,
    "quietFrom" INTEGER,
    "quietTo" INTEGER,
    "utcOffset" INTEGER NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PushDevice_pkey" PRIMARY KEY ("sessionId")
);

-- CreateIndex
CREATE UNIQUE INDEX "PushDevice_token_key" ON "PushDevice"("token");

-- AddForeignKey
ALTER TABLE "PushDevice" ADD CONSTRAINT "PushDevice_sessionId_fkey" FOREIGN KEY ("sessionId") REFERENCES "Session"("id") ON DELETE CASCADE ON UPDATE CASCADE;
