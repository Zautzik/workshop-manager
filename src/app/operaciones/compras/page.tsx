'use client';

import { Suspense } from 'react';
import { useRouter, useSearchParams } from 'next/navigation';
import ProtectedRoute from '@/components/ProtectedRoute';
import PurchasesManagement from '@/components/admin/PurchasesManagement';
import { SuppliersDirectory } from '@/components/admin/SuppliersDirectory';
import { PurchaseReportsTab } from '@/components/admin/PurchaseReportsTab';
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs';
import { Skeleton } from '@/components/ui/skeleton';
import { BarChart3, ShoppingCart, Truck } from 'lucide-react';
import { PageShell } from '@/components/layout/PageShell';

const VALID_TABS = ['compras', 'proveedores', 'reportes'] as const;
type TabKey = (typeof VALID_TABS)[number];

function ComprasTabs() {
  const router = useRouter();
  const params = useSearchParams();
  const requested = params.get('tab');
  const active: TabKey = (VALID_TABS as readonly string[]).includes(requested ?? '')
    ? (requested as TabKey)
    : 'compras';

  const onChange = (value: string) => {
    const sp = new URLSearchParams(Array.from(params.entries()));
    sp.set('tab', value);
    router.replace(`/operaciones/compras?${sp.toString()}`, { scroll: false });
  };

  return (
    <Tabs value={active} onValueChange={onChange} className="w-full">
      <TabsList className="grid w-full max-w-lg grid-cols-3">
        <TabsTrigger value="compras" className="gap-2">
          <ShoppingCart className="h-4 w-4" /> Compras
        </TabsTrigger>
        <TabsTrigger value="proveedores" className="gap-2">
          <Truck className="h-4 w-4" /> Proveedores
        </TabsTrigger>
        <TabsTrigger value="reportes" className="gap-2">
          <BarChart3 className="h-4 w-4" /> Reportes
        </TabsTrigger>
      </TabsList>

      <TabsContent value="compras" className="mt-6">
        <PurchasesManagement />
      </TabsContent>
      <TabsContent value="proveedores" className="mt-6">
        <SuppliersDirectory />
      </TabsContent>
      <TabsContent value="reportes" className="mt-6">
        <PurchaseReportsTab />
      </TabsContent>
    </Tabs>
  );
}

export default function PurchasesPage() {
  return (
    <ProtectedRoute allowedRoles={['admin', 'manager', 'supervisor', 'abastecimiento']}>
      <PageShell>
        <div>
          <h1 className="text-xl sm:text-2xl font-bold text-foreground">Compras</h1>
          <p className="text-sm text-muted-foreground mt-1">Órdenes de compra y proveedores</p>
        </div>
        <Suspense fallback={<Skeleton className="h-96 w-full" />}>
          <ComprasTabs />
        </Suspense>
      </PageShell>
    </ProtectedRoute>
  );
}
