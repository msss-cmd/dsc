'use client';

import { useState, useEffect } from 'react';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
  DialogFooter,
} from '@/components/ui/dialog';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import { Label } from '@/components/ui/label';
import { Textarea } from '@/components/ui/textarea';
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select';
import { Separator } from '@/components/ui/separator';
import { ScrollArea } from '@/components/ui/scroll-area';
import {
  FileText,
  CheckCircle2,
  XCircle,
  AlertCircle,
  Eye,
  Calendar,
  Mail,
  Phone,
  MapPin,
  Building,
  CreditCard,
} from 'lucide-react';
import { createClient } from '@/lib/supabase/client';
import {
  KycStatus,
  DocumentType,
  KYC_STATUS_LABELS,
  KYC_STATUS_COLORS,
  DOCUMENT_TYPE_LABELS,
} from '@/types/kyc';
import { Alert, AlertDescription } from '@/components/ui/alert';

interface KycSubmission {
  id: string;
  user_id: string;
  user_type: 'individual' | 'business';
  full_name: string;
  date_of_birth?: string;
  nationality?: string;
  phone: string;
  address_line1: string;
  address_line2?: string;
  city: string;
  state?: string;
  postal_code: string;
  country: string;
  business_name?: string;
  business_registration_number?: string;
  tax_identification_number?: string;
  business_type?: string;
  bank_name?: string;
  account_holder_name?: string;
  iban?: string;
  swift_code?: string;
  status: KycStatus;
  submitted_at: string;
  reviewed_at?: string;
  approved_at?: string;
  rejected_at?: string;
  reviewed_by?: string;
  rejection_reason?: string;
  admin_notes?: string;
}

interface KycDocument {
  id: string;
  document_type: DocumentType;
  file_name: string;
  file_path: string;
  uploaded_at: string;
  is_verified: boolean;
}

interface KycDetailModalProps {
  submissionId: string | null;
  open: boolean;
  onClose: () => void;
  onUpdate: () => void;
}

const REJECTION_REASONS = [
  'Unclear or low-quality documents',
  'Documents expired',
  'Information mismatch',
  'Incomplete submission',
  'Suspected fraudulent activity',
  'Other (specify in notes)',
];

export function KycDetailModal({
  submissionId,
  open,
  onClose,
  onUpdate,
}: KycDetailModalProps) {
  const [loading, setLoading] = useState(false);
  const [processing, setProcessing] = useState(false);
  const [submission, setSubmission] = useState<KycSubmission | null>(null);
  const [documents, setDocuments] = useState<KycDocument[]>([]);
  const [adminNotes, setAdminNotes] = useState('');
  const [rejectionReason, setRejectionReason] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);
  const [selectedImage, setSelectedImage] = useState<string | null>(null);

  const supabase = createClient();

  useEffect(() => {
    if (open && submissionId) {
      loadSubmissionDetails();
    } else {
      resetState();
    }
  }, [open, submissionId]);

  const resetState = () => {
    setSubmission(null);
    setDocuments([]);
    setAdminNotes('');
    setRejectionReason('');
    setError(null);
    setSuccess(null);
    setSelectedImage(null);
  };

  const loadSubmissionDetails = async () => {
    if (!submissionId) return;

    try {
      setLoading(true);
      setError(null);

      const response = await fetch(`/api/admin/kyc/${submissionId}`);
      const result = await response.json();

      if (!result.success) {
        throw new Error(result.error?.message || 'Failed to load submission');
      }

      setSubmission(result.data.submission);
      setDocuments(result.data.documents);
      setAdminNotes(result.data.submission.admin_notes || '');
    } catch (err: any) {
      console.error('Error loading submission:', err);
      setError(err.message || 'Failed to load submission details');
    } finally {
      setLoading(false);
    }
  };

  const handleApprove = async () => {
    if (!submissionId) return;

    try {
      setProcessing(true);
      setError(null);
      setSuccess(null);

      const response = await fetch(`/api/admin/kyc/${submissionId}/approve`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ admin_notes: adminNotes }),
      });

      const result = await response.json();

      if (!result.success) {
        throw new Error(result.error?.message || 'Failed to approve KYC');
      }

      setSuccess('KYC approved successfully!');
      setTimeout(() => {
        onUpdate();
        onClose();
      }, 1500);
    } catch (err: any) {
      console.error('Error approving KYC:', err);
      setError(err.message || 'Failed to approve KYC');
    } finally {
      setProcessing(false);
    }
  };

  const handleReject = async () => {
    if (!submissionId || !rejectionReason) {
      setError('Please select a rejection reason');
      return;
    }

    try {
      setProcessing(true);
      setError(null);
      setSuccess(null);

      const response = await fetch(`/api/admin/kyc/${submissionId}/reject`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          rejection_reason: rejectionReason,
          admin_notes: adminNotes,
        }),
      });

      const result = await response.json();

      if (!result.success) {
        throw new Error(result.error?.message || 'Failed to reject KYC');
      }

      setSuccess('KYC rejected');
      setTimeout(() => {
        onUpdate();
        onClose();
      }, 1500);
    } catch (err: any) {
      console.error('Error rejecting KYC:', err);
      setError(err.message || 'Failed to reject KYC');
    } finally {
      setProcessing(false);
    }
  };

  const viewDocument = async (filePath: string) => {
    try {
      const { data } = supabase.storage.from('kyc-documents').getPublicUrl(filePath);
      window.open(data.publicUrl, '_blank');
    } catch (err) {
      console.error('Error viewing document:', err);
      setError('Failed to view document');
    }
  };

  if (!submission && !loading) return null;

  return (
    <Dialog open={open} onOpenChange={onClose}>
      <DialogContent className="max-w-4xl max-h-[90vh] overflow-hidden flex flex-col">
        <DialogHeader>
          <DialogTitle>KYC Submission Details</DialogTitle>
          <DialogDescription>
            Review and approve or reject this KYC submission
          </DialogDescription>
        </DialogHeader>

        {loading ? (
          <div className="flex items-center justify-center py-8">
            <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-primary"></div>
          </div>
        ) : (
          <ScrollArea className="flex-1 pr-4">
            <div className="space-y-6">
              {/* Alerts */}
              {error && (
                <Alert variant="destructive">
                  <AlertCircle className="h-4 w-4" />
                  <AlertDescription>{error}</AlertDescription>
                </Alert>
              )}

              {success && (
                <Alert className="border-green-500 bg-green-50">
                  <CheckCircle2 className="h-4 w-4 text-green-600" />
                  <AlertDescription className="text-green-800">{success}</AlertDescription>
                </Alert>
              )}

              {/* Status Badge */}
              {submission && (
                <div className="flex items-center gap-3">
                  <Badge
                    variant={
                      submission.status === 'approved'
                        ? 'default'
                        : submission.status === 'rejected'
                        ? 'destructive'
                        : 'secondary'
                    }
                    className="text-sm px-3 py-1"
                  >
                    {KYC_STATUS_LABELS[submission.status]}
                  </Badge>
                  <Badge variant="outline" className="capitalize">
                    {submission.user_type}
                  </Badge>
                </div>
              )}

              {/* Personal Information */}
              {submission && (
                <>
                  <div>
                    <h3 className="text-lg font-semibold mb-3 flex items-center gap-2">
                      <Mail className="h-5 w-5" />
                      Personal Information
                    </h3>
                    <div className="grid grid-cols-2 gap-4">
                      <div>
                        <Label className="text-muted-foreground">Full Name</Label>
                        <p className="font-medium">{submission.full_name}</p>
                      </div>
                      <div>
                        <Label className="text-muted-foreground">Phone</Label>
                        <p className="font-medium">{submission.phone}</p>
                      </div>
                      {submission.date_of_birth && (
                        <div>
                          <Label className="text-muted-foreground">Date of Birth</Label>
                          <p className="font-medium">
                            {new Date(submission.date_of_birth).toLocaleDateString()}
                          </p>
                        </div>
                      )}
                      {submission.nationality && (
                        <div>
                          <Label className="text-muted-foreground">Nationality</Label>
                          <p className="font-medium">{submission.nationality}</p>
                        </div>
                      )}
                    </div>
                  </div>

                  <Separator />

                  {/* Address */}
                  <div>
                    <h3 className="text-lg font-semibold mb-3 flex items-center gap-2">
                      <MapPin className="h-5 w-5" />
                      Address
                    </h3>
                    <div className="space-y-1">
                      <p>{submission.address_line1}</p>
                      {submission.address_line2 && <p>{submission.address_line2}</p>}
                      <p>
                        {submission.city}
                        {submission.state && `, ${submission.state}`}
                      </p>
                      <p>
                        {submission.postal_code}, {submission.country}
                      </p>
                    </div>
                  </div>

                  {/* Business Information */}
                  {submission.user_type === 'business' && (
                    <>
                      <Separator />
                      <div>
                        <h3 className="text-lg font-semibold mb-3 flex items-center gap-2">
                          <Building className="h-5 w-5" />
                          Business Information
                        </h3>
                        <div className="grid grid-cols-2 gap-4">
                          <div>
                            <Label className="text-muted-foreground">Business Name</Label>
                            <p className="font-medium">
                              {submission.business_name || 'N/A'}
                            </p>
                          </div>
                          <div>
                            <Label className="text-muted-foreground">Registration Number</Label>
                            <p className="font-medium">
                              {submission.business_registration_number || 'N/A'}
                            </p>
                          </div>
                          <div>
                            <Label className="text-muted-foreground">Tax ID</Label>
                            <p className="font-medium">
                              {submission.tax_identification_number || 'N/A'}
                            </p>
                          </div>
                          <div>
                            <Label className="text-muted-foreground">Business Type</Label>
                            <p className="font-medium">{submission.business_type || 'N/A'}</p>
                          </div>
                        </div>
                      </div>
                    </>
                  )}

                  {/* Bank Information */}
                  {submission.bank_name && (
                    <>
                      <Separator />
                      <div>
                        <h3 className="text-lg font-semibold mb-3 flex items-center gap-2">
                          <CreditCard className="h-5 w-5" />
                          Bank Information
                        </h3>
                        <div className="grid grid-cols-2 gap-4">
                          <div>
                            <Label className="text-muted-foreground">Bank Name</Label>
                            <p className="font-medium">{submission.bank_name}</p>
                          </div>
                          <div>
                            <Label className="text-muted-foreground">Account Holder</Label>
                            <p className="font-medium">
                              {submission.account_holder_name || 'N/A'}
                            </p>
                          </div>
                          <div>
                            <Label className="text-muted-foreground">IBAN</Label>
                            <p className="font-medium font-mono text-sm">
                              {submission.iban || 'N/A'}
                            </p>
                          </div>
                          <div>
                            <Label className="text-muted-foreground">SWIFT Code</Label>
                            <p className="font-medium">{submission.swift_code || 'N/A'}</p>
                          </div>
                        </div>
                      </div>
                    </>
                  )}

                  <Separator />

                  {/* Documents */}
                  <div>
                    <h3 className="text-lg font-semibold mb-3 flex items-center gap-2">
                      <FileText className="h-5 w-5" />
                      Documents ({documents.length})
                    </h3>
                    {documents.length === 0 ? (
                      <p className="text-muted-foreground text-sm">No documents uploaded</p>
                    ) : (
                      <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
                        {documents.map((doc) => (
                          <div
                            key={doc.id}
                            className="flex items-center justify-between p-3 border rounded-lg hover:bg-muted/50"
                          >
                            <div className="flex-1">
                              <p className="font-medium text-sm">
                                {DOCUMENT_TYPE_LABELS[doc.document_type]}
                              </p>
                              <p className="text-xs text-muted-foreground truncate">
                                {doc.file_name}
                              </p>
                              <p className="text-xs text-muted-foreground">
                                {new Date(doc.uploaded_at).toLocaleDateString()}
                              </p>
                            </div>
                            <Button
                              variant="outline"
                              size="sm"
                              onClick={() => viewDocument(doc.file_path)}
                            >
                              <Eye className="h-4 w-4" />
                            </Button>
                          </div>
                        ))}
                      </div>
                    )}
                  </div>

                  <Separator />

                  {/* Review Section */}
                  <div className="space-y-4">
                    <h3 className="text-lg font-semibold">Review</h3>

                    <div>
                      <Label htmlFor="admin-notes">Admin Notes (Internal)</Label>
                      <Textarea
                        id="admin-notes"
                        value={adminNotes}
                        onChange={(e) => setAdminNotes(e.target.value)}
                        placeholder="Internal notes about this submission..."
                        rows={3}
                        className="mt-2"
                      />
                    </div>

                    <div>
                      <Label htmlFor="rejection-reason">Rejection Reason (if rejecting)</Label>
                      <Select value={rejectionReason} onValueChange={setRejectionReason}>
                        <SelectTrigger id="rejection-reason" className="mt-2">
                          <SelectValue placeholder="Select reason..." />
                        </SelectTrigger>
                        <SelectContent>
                          {REJECTION_REASONS.map((reason) => (
                            <SelectItem key={reason} value={reason}>
                              {reason}
                            </SelectItem>
                          ))}
                        </SelectContent>
                      </Select>
                    </div>
                  </div>

                  {/* Submission Timeline */}
                  <div className="text-xs text-muted-foreground space-y-1">
                    <p className="flex items-center gap-2">
                      <Calendar className="h-3 w-3" />
                      Submitted: {new Date(submission.submitted_at).toLocaleString()}
                    </p>
                    {submission.reviewed_at && (
                      <p className="flex items-center gap-2">
                        <Calendar className="h-3 w-3" />
                        Reviewed: {new Date(submission.reviewed_at).toLocaleString()}
                      </p>
                    )}
                  </div>
                </>
              )}
            </div>
          </ScrollArea>
        )}

        <DialogFooter className="flex-shrink-0">
          {submission && submission.status === 'pending' && (
            <div className="flex gap-2 w-full">
              <Button
                variant="outline"
                onClick={onClose}
                disabled={processing}
                className="flex-1"
              >
                Cancel
              </Button>
              <Button
                variant="destructive"
                onClick={handleReject}
                disabled={processing || !rejectionReason}
                className="flex-1"
              >
                <XCircle className="mr-2 h-4 w-4" />
                Reject
              </Button>
              <Button
                onClick={handleApprove}
                disabled={processing}
                className="flex-1 bg-green-600 hover:bg-green-700"
              >
                <CheckCircle2 className="mr-2 h-4 w-4" />
                Approve
              </Button>
            </div>
          )}
          {submission && submission.status !== 'pending' && (
            <Button variant="outline" onClick={onClose}>
              Close
            </Button>
          )}
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
