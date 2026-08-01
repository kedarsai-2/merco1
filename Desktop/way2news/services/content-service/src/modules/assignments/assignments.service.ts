import { ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { CreateAssignmentDto } from './dto/create-assignment.dto';
import { AssignmentsRepository } from './assignments.repository';
import { AssignmentRecord } from './assignments.types';

@Injectable()
export class AssignmentsService {
  constructor(private readonly repository: AssignmentsRepository) {}

  create(editorId: string, payload: CreateAssignmentDto): Promise<AssignmentRecord> {
    return this.repository.create({
      reporterId: payload.reporterId,
      createdBy: editorId,
      title: payload.title,
      brief: payload.brief ?? '',
      location: payload.location ?? '',
      priority: payload.priority ?? 'normal',
      dueAt: payload.dueAt ?? null,
    });
  }

  listForUser(userId: string, roles: string[]): Promise<AssignmentRecord[]> {
    if (roles.includes('editor') || roles.includes('admin')) {
      return this.repository.listAll();
    }
    return this.repository.listForReporter(userId);
  }

  async accept(reporterId: string, id: string): Promise<AssignmentRecord> {
    const updated = await this.repository.updateStatus(id, reporterId, 'accepted');
    if (!updated) throw new NotFoundException('Assignment not found');
    return updated;
  }

  async decline(reporterId: string, id: string): Promise<AssignmentRecord> {
    const updated = await this.repository.updateStatus(id, reporterId, 'declined');
    if (!updated) throw new NotFoundException('Assignment not found');
    return updated;
  }

  async getForUser(userId: string, roles: string[], id: string): Promise<AssignmentRecord> {
    const assignment = await this.repository.findById(id);
    if (!assignment) throw new NotFoundException('Assignment not found');
    const isStaff = roles.includes('editor') || roles.includes('admin');
    if (!isStaff && assignment.reporterId !== userId) {
      throw new ForbiddenException('You can only view your own assignments');
    }
    return assignment;
  }
}
