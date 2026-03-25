import { useAppState } from '@/context/AppContext';
import { FileText, Video, ClipboardList, Users, CheckCircle } from 'lucide-react';

export default function TrainingPage() {
  const { trainingDocs } = useAppState();

  const typeIcon = { document: FileText, video: Video, sop: ClipboardList };

  return (
    <div className="animate-fade-in space-y-6">
      <div>
        <h1 className="text-2xl font-bold tracking-tight">Training</h1>
        <p className="text-sm text-muted-foreground mt-1">Training documents, videos & SOPs</p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
        {trainingDocs.map(doc => {
          const Icon = typeIcon[doc.type];
          const completionRate = doc.assignedTo.length > 0
            ? (doc.completedBy.length / doc.assignedTo.length) * 100
            : 0;
          return (
            <div key={doc.id} className="stat-card">
              <div className="flex items-start gap-3 mb-3">
                <div className="rounded-lg p-2 bg-muted">
                  <Icon className="h-4 w-4 text-muted-foreground" />
                </div>
                <div className="flex-1">
                  <h3 className="font-medium text-sm">{doc.title}</h3>
                  <span className="text-xs text-muted-foreground capitalize">{doc.type}</span>
                </div>
              </div>

              <div className="space-y-2 text-sm">
                <div className="flex items-center gap-2">
                  <Users className="h-3.5 w-3.5 text-muted-foreground" />
                  <span className="text-muted-foreground">Assigned: {doc.assignedTo.join(', ')}</span>
                </div>
                <div className="flex items-center gap-2">
                  <CheckCircle className="h-3.5 w-3.5 text-profit" />
                  <span className="text-muted-foreground">
                    Completed: {doc.completedBy.length > 0 ? doc.completedBy.join(', ') : 'None'}
                  </span>
                </div>
              </div>

              <div className="mt-3 pt-3 border-t">
                <div className="flex justify-between text-xs mb-1">
                  <span className="text-muted-foreground">Completion</span>
                  <span className="font-medium">{completionRate.toFixed(0)}%</span>
                </div>
                <div className="h-1.5 rounded-full bg-muted overflow-hidden">
                  <div className="h-full rounded-full transition-all" style={{ width: `${completionRate}%`, background: 'hsl(var(--profit))' }} />
                </div>
              </div>

              <p className="text-xs text-muted-foreground mt-2">Added {doc.createdAt}</p>
            </div>
          );
        })}
      </div>
    </div>
  );
}
