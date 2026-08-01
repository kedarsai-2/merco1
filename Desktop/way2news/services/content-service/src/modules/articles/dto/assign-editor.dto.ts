import { IsUUID } from 'class-validator';

export class AssignEditorDto {
  @IsUUID()
  editorId!: string;
}
