-- CreateTable
CREATE TABLE "ThreatAnalysis" (
    "id" UUID NOT NULL,
    "ownerId" UUID NOT NULL,
    "kind" TEXT NOT NULL,
    "band" TEXT NOT NULL,
    "findings" TEXT[],
    "engineVersion" TEXT NOT NULL,
    "feedback" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ThreatAnalysis_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ThreatSource" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "url" TEXT,

    CONSTRAINT "ThreatSource_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ThreatIndicator" (
    "id" UUID NOT NULL,
    "hostname" TEXT NOT NULL,
    "sourceId" UUID NOT NULL,
    "verifiedAt" TIMESTAMP(3) NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ThreatIndicator_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "ThreatAnalysis_ownerId_createdAt_idx" ON "ThreatAnalysis"("ownerId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "ThreatSource_name_key" ON "ThreatSource"("name");

-- CreateIndex
CREATE INDEX "ThreatIndicator_expiresAt_idx" ON "ThreatIndicator"("expiresAt");

-- CreateIndex
CREATE UNIQUE INDEX "ThreatIndicator_hostname_sourceId_key" ON "ThreatIndicator"("hostname", "sourceId");

-- AddForeignKey
ALTER TABLE "ThreatAnalysis" ADD CONSTRAINT "ThreatAnalysis_ownerId_fkey" FOREIGN KEY ("ownerId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ThreatIndicator" ADD CONSTRAINT "ThreatIndicator_sourceId_fkey" FOREIGN KEY ("sourceId") REFERENCES "ThreatSource"("id") ON DELETE CASCADE ON UPDATE CASCADE;
