'use client';
import { Suspense } from 'react';
import { useRouter, useSearchParams } from 'next/navigation';
import ProtectedRoute from '@/components/ProtectedRoute';
import { HojaProduccion } from '@/components/workflow/HojaProduccion';
import { HojaTaller } from '@/components/workflow/HojaTaller';
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs';
import { Skeleton } from '@/components/ui/skeleton';
import { PageShell } from '@/components/layout/PageShell';

function Hojas() {
  const router = useRouter();
  const view = useSearchParams().get('vista') === 'taller' ? 'taller' : 'maquinas';
  return (
    <Tabs value={view} onValueChange={(v) => router.replace(`/operaciones/hoja-produccion?vista=${v}`, { scroll: false })}>
      <TabsList className="print:hidden">
        <TabsTrigger value="maquinas">Por máquina</TabsTrigger>
        <TabsTrigger value="taller">Taller por estación</TabsTrigger>
      </TabsList>
      <TabsContent value="maquinas" className="mt-4">
        <HojaProduccion />
      </TabsContent>
      <TabsContent value="taller" className="mt-4">
        <HojaTaller />
      </TabsContent>
    </Tabs>
  );
}

export default function HojaProduccionPage() {
  return (
    <ProtectedRoute allowedRoles={['admin', 'supervisor', 'manager']}>
      <PageShell>
        <div className="print:hidden">
          <h1 className="text-xl sm:text-2xl font-bold text-foreground">Hoja de Producción</h1>
          <p className="text-sm text-muted-foreground mt-1">
            El plan del día por máquina, y el taller manual por estación y día de entrega
          </p>
        </div>
        <Suspense fallback={<Skeleton className="h-96 w-full" />}>
          <Hojas />
        </Suspense>
      </PageShell>
    </ProtectedRoute>
  );
}
