-- CreateEnum
CREATE TYPE "EmployeeType" AS ENUM ('FULL_TIME', 'PART_TIME');

-- CreateEnum
CREATE TYPE "ShiftType" AS ENUM ('MORNING', 'AFTERNOON', 'FULL_DAY');

-- RewardPenaltyType already exists, so we do not create it again.

-- AlterTable
ALTER TABLE "Employee" ADD COLUMN     "employeeCode" TEXT,
ADD COLUMN     "hourlyRate" DOUBLE PRECISION,
ADD COLUMN     "salaryCoefficient" DOUBLE PRECISION DEFAULT 1.0,
ADD COLUMN     "type" "EmployeeType" NOT NULL DEFAULT 'FULL_TIME';

-- DATA MIGRATION: Update existing employees with a default code
UPDATE "Employee" SET "employeeCode" = 'EMP-' || substring(id::text, 1, 8) WHERE "employeeCode" IS NULL;

-- AlterTable
ALTER TABLE "Employee" ALTER COLUMN "employeeCode" SET NOT NULL;

-- AlterTable
ALTER TABLE "Position" ADD COLUMN     "description" TEXT;

-- AlterTable
ALTER TABLE "Shift" ADD COLUMN     "type" "ShiftType";

-- DATA MIGRATION: Update existing shifts
UPDATE "Shift" SET "type" = 'FULL_DAY' WHERE "type" IS NULL;

-- AlterTable
ALTER TABLE "Shift" ALTER COLUMN "type" SET NOT NULL;

-- AlterTable
ALTER TABLE "Shift" ALTER COLUMN "startTime" SET DATA TYPE TIME USING "startTime"::time;
ALTER TABLE "Shift" ALTER COLUMN "endTime" SET DATA TYPE TIME USING "endTime"::time;

-- AlterTable
ALTER TABLE "Attendance" ADD COLUMN     "earlyMinutes" INTEGER NOT NULL DEFAULT 0,
ADD COLUMN     "lateMinutes" INTEGER NOT NULL DEFAULT 0;

-- AlterTable
ALTER TABLE "Payroll" ADD COLUMN     "allowance" DOUBLE PRECISION DEFAULT 0,
ADD COLUMN     "baseSalary" DOUBLE PRECISION,
ADD COLUMN     "overtimeHours" DOUBLE PRECISION DEFAULT 0,
ADD COLUMN     "salaryCoefficient" DOUBLE PRECISION,
ADD COLUMN     "standardWorkHours" DOUBLE PRECISION DEFAULT 0,
ADD COLUMN     "totalOTAmount" DOUBLE PRECISION DEFAULT 0,
ADD COLUMN     "totalWorkAmount" DOUBLE PRECISION DEFAULT 0;

-- DATA MIGRATION: Move basicSalary to baseSalary if possible
UPDATE "Payroll" SET "baseSalary" = "basicSalary";

-- AlterTable
ALTER TABLE "Payroll" DROP COLUMN "basicSalary";

-- CreateIndex
CREATE UNIQUE INDEX "Employee_employeeCode_key" ON "Employee"("employeeCode");
