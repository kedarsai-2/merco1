export type MediaAssetStatus = 'pending' | 'ready' | 'failed';

export type MediaAssetRecord = {
  id: string;
  articleId: string | null;
  type: string;
  url: string;
  mimeType: string | null;
  fileName: string | null;
  storageKey: string | null;
  status: MediaAssetStatus;
  uploadedBy: string;
  createdAt: string;
};

export type PresignResult = {
  assetId: string;
  uploadUrl: string;
  uploadMethod: 'PUT' | 'POST';
  publicUrl: string;
  headers?: Record<string, string>;
};
