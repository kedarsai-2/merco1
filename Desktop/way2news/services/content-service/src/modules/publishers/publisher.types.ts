export type PublisherRecord = {
  id: string;
  name: string;
  logoUrl: string | null;
  sourceType: string;
  websiteUrl: string | null;
  description: string | null;
  isActive: boolean;
  createdAt: string;
  updatedAt: string;
};

export type CreatePublisherPayload = {
  name: string;
  logoUrl?: string | null;
  sourceType?: string;
  websiteUrl?: string | null;
  description?: string | null;
};

export type UpdatePublisherPayload = Partial<CreatePublisherPayload> & {
  isActive?: boolean;
};
