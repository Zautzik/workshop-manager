'use client';

/**
 * Centro de Desarrollo de Talento — how each person grows.
 *
 * Deliberately its own workspace, not a section of the operational console:
 * different audience, different cadence, different intent. A supervisor opens
 * the console every morning; this one gets opened when someone is being trained,
 * certified or rewarded. Four scattered pages, one place.
 */

import { Suspense } from 'react';
import dynamic from 'next/dynamic';
import ProtectedRoute from '@/components/ProtectedRoute';
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs';
import { Skeleton } from '@/components/ui/skeleton';
import { Network, GraduationCap, Award, Gift } from 'lucide-react';
import { CertificacionesContent } from '@/components/hr/CertificacionesContent';
import { IncentivosContent } from '@/components/hr/IncentivosContent';
import { useTabFromUrl } from '@/hooks/use-tab-from-url';
import { PageShell } from '@/components/layout/PageShell';
import { useAuth } from '@/contexts/AuthContext';

// Both are heavy trees; keep them out of the initial bundle.
const CraftSkillTree = dynamic(() => import('@/components/hr/CraftSkillTree'));
// Venía de /personas/habilidades, que se plegó en esta pestaña. Sin esto el
// panel se habría perdido en silencio: la pestaña sólo tenía el árbol.
const HorasReales = dynamic(
  () => import('@/components/hr/HorasReales').then((m) => m.HorasReales),
);
const TrainingKnowledgeBase = dynamic(() => import('@/components/admin/TrainingKnowledgeBase'));

const loading = (
  <div className="space-y-4 pt-4">
    <Skeleton className="h-10 w-48" />
    <Skeleton className="h-[600px] w-full" />
  </div>
);

// Las rutas que esta pantalla absorbió redirigen a `?tab=…`, así que la
// pestaña inicial sale de la URL. Componente aparte porque `useSearchParams`
// necesita un `<Suspense>` por encima.
const TABS = ['habilidades', 'capacitacion', 'certificaciones', 'incentivos'] as const;

/**
 * Incentivos es plata: la API (`/api/incentives`) es sólo admin y hr_manager.
 * El supervisor entra a esta pantalla, veía la pestaña y le respondía 403
 * (F5, 2026-12-01). Se muestra sólo a quien la puede leer.
 */
const INCENTIVE_ROLES = ['admin', 'hr_manager'];

function TalentoTabs() {
  const { role } = useAuth();
  const canSeeIncentives = !!role && INCENTIVE_ROLES.includes(role);
  const tabs = canSeeIncentives ? TABS : TABS.filter((t) => t !== 'incentivos');
  const initial = useTabFromUrl(tabs, 'habilidades');
  return (
        <Tabs defaultValue={initial} className="w-full">
          <TabsList>
            <TabsTrigger value="habilidades" className="gap-1.5">
              <Network className="h-4 w-4" /> Habilidades
            </TabsTrigger>
            <TabsTrigger value="capacitacion" className="gap-1.5">
              <GraduationCap className="h-4 w-4" /> Capacitación
            </TabsTrigger>
            <TabsTrigger value="certificaciones" className="gap-1.5">
              <Award className="h-4 w-4" /> Certificaciones
            </TabsTrigger>
            {canSeeIncentives && (
              <TabsTrigger value="incentivos" className="gap-1.5">
                <Gift className="h-4 w-4" /> Incentivos
              </TabsTrigger>
            )}
          </TabsList>

          <TabsContent value="habilidades" className="mt-4">
            <Suspense fallback={loading}>
              {/* Lo que el taller ya sabe va antes de lo que hay que declarar a
                  mano — el orden viene de /personas/habilidades y se conserva. */}
              <div className="space-y-6">
                <HorasReales />
                <CraftSkillTree />
              </div>
            </Suspense>
          </TabsContent>

          <TabsContent value="capacitacion" className="mt-4">
            <Suspense fallback={loading}>
              <TrainingKnowledgeBase />
            </Suspense>
          </TabsContent>

          <TabsContent value="certificaciones" className="mt-4">
            <Suspense fallback={loading}>
              <CertificacionesContent />
            </Suspense>
          </TabsContent>

          {canSeeIncentives && (
            <TabsContent value="incentivos" className="mt-4">
              <Suspense fallback={loading}>
                <IncentivosContent />
              </Suspense>
            </TabsContent>
          )}
        </Tabs>
  );
}

export default function DesarrolloTalentoPage() {
  return (
    <ProtectedRoute allowedRoles={['admin', 'hr_manager', 'supervisor']}>
      <PageShell>
        <div>
          <h1 className="text-xl sm:text-2xl font-bold text-foreground">Desarrollo de Talento</h1>
          <p className="text-sm text-muted-foreground mt-1">
            Cómo crece cada persona: competencias, formación, acreditaciones y reconocimiento
          </p>
        </div>

        <Suspense fallback={loading}>
          <TalentoTabs />
        </Suspense>
      </PageShell>
    </ProtectedRoute>
  );
}
