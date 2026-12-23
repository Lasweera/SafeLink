-- AlterTable
ALTER TABLE "SharedReview" ADD COLUMN     "analysisId" UUID,
ALTER COLUMN "assessmentId" DROP NOT NULL;

-- AddForeignKey
ALTER TABLE "SharedReview" ADD CONSTRAINT "SharedReview_analysisId_fkey" FOREIGN KEY ("analysisId") REFERENCES "ThreatAnalysis"("id") ON DELETE CASCADE ON UPDATE CASCADE;
