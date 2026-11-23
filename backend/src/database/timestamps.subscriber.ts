import { EntitySubscriberInterface, EventSubscriber, InsertEvent, UpdateEvent } from 'typeorm';

/**
 * Legacy (Prisma-created) tables declare `updatedAt`/`lastActive` as NOT NULL without a
 * DB default, while TypeORM inserts `DEFAULT` for date columns. Fill them in JS so inserts
 * work on both old and migrated schemas.
 */
@EventSubscriber()
export class TimestampsSubscriber implements EntitySubscriberInterface {
  beforeInsert(event: InsertEvent<any>) {
    const entity = event.entity;
    if (!entity) return;
    const now = new Date();
    for (const col of [event.metadata.createDateColumn, event.metadata.updateDateColumn]) {
      if (col && col.getEntityValue(entity) == null) {
        col.setEntityValue(entity, now);
      }
    }
  }

  beforeUpdate(event: UpdateEvent<any>) {
    const col = event.metadata.updateDateColumn;
    if (event.entity && col) {
      col.setEntityValue(event.entity, new Date());
    }
  }
}
