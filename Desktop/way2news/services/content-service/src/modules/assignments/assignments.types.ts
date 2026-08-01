export type AssignmentStatus = 'new' | 'accepted' | 'declined' | 'submitted';

export type AssignmentRecord = {
  id: string;
  reporterId: string;
  createdBy: string;
  title: string;
  brief: string;
  location: string;
  priority: string;
  status: AssignmentStatus;
  dueAt: string | null;
  createdAt: string;
  updatedAt: string;
};
