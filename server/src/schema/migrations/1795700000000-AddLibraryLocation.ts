import { Kysely, sql } from 'kysely';

export async function up(db: Kysely<any>): Promise<void> {
  await sql`ALTER TABLE "library" ADD "isLocation" boolean NOT NULL DEFAULT false;`.execute(db);
  await sql`ALTER TABLE "library" ADD "locationGroup" character varying;`.execute(db);
  await sql`ALTER TABLE "library" ADD "albumId" uuid;`.execute(db);
  await sql`ALTER TABLE "library" ADD CONSTRAINT "library_albumId_fkey" FOREIGN KEY ("albumId") REFERENCES "album" ("id") ON UPDATE CASCADE ON DELETE SET NULL;`.execute(db);
  await sql`CREATE INDEX "library_albumId_idx" ON "library" ("albumId");`.execute(db);
}

export async function down(db: Kysely<any>): Promise<void> {
  await sql`DROP INDEX "library_albumId_idx";`.execute(db);
  await sql`ALTER TABLE "library" DROP CONSTRAINT "library_albumId_fkey";`.execute(db);
  await sql`ALTER TABLE "library" DROP COLUMN "albumId";`.execute(db);
  await sql`ALTER TABLE "library" DROP COLUMN "locationGroup";`.execute(db);
  await sql`ALTER TABLE "library" DROP COLUMN "isLocation";`.execute(db);
}
