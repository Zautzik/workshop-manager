/**
 * The master-data lists of D2 (plan.md): what each spreadsheet has, how a row
 * is checked, and the SQL that loads it.
 *
 * One spreadsheet per list, signed off by the person who owns it. The loader
 * reads, checks every row, and writes ONE SQL file that goes through
 * `npm run db:dry-run` before anyone applies it.
 *
 * Loading rules, the same for every list:
 *   - Each row is found by its key (RUT, code, name…). Found → updated;
 *     not found → inserted. Loading the same file twice changes nothing.
 *   - A blank cell never erases what the database has: only filled cells
 *     are written. To clear a value, do it in the app.
 *   - An ERROR stops the file (nothing of it is loaded until it is fixed).
 *     A WARNING loads the row and tells you what is missing (a client
 *     without giro loads, but cannot be invoiced until it has one).
 *
 * Not here, on purpose: users and logins (created in the app, each person
 * sets their own password), inventory and opening stock (the existing
 * inventory importer), shifts, rotations and maintenance (their own screens).
 */

import { ENGINE_CATALOG_KEYS } from '@/lib/costing-resolver';
import {
	type Cell,
	type Read,
	readBool,
	readChoice,
	readDate,
	readEmail,
	readNumber,
	readRut,
	readText,
} from './parse';

export type Value = string | number | boolean | string[] | null;
export type Row = Record<string, Value>;

export interface Problem {
	list: string;
	/** Spreadsheet row number as Excel shows it (header = 1). 0 = the whole file. */
	row: number;
	column?: string;
	message: string;
	level: 'error' | 'aviso';
}

export interface Column {
	header: string;
	field: string;
	required?: boolean;
	help: string;
	example?: string;
	read: (c: Cell) => Read<Value>;
}

export interface ListDef {
	id: string;
	title: string;
	/** Who checks and signs the list (A3 of plan.md). */
	owner: string;
	columns: Column[];
	/** Rows the template comes with (the tarifas the engine needs). */
	prefill?: Row[];
	/** The field(s) that identify a row; repeated keys in one file are an error. */
	key: (r: Row) => string | null;
	/** Checks that need several cells of one row. */
	check?: (r: Row, problem: (message: string, level?: 'error' | 'aviso', column?: string) => void) => void;
	/**
	 * Checks over the whole file. `rows` are the rows that will load; `all` is
	 * every row the file has, loading or not (a tarifa left blank or with an
	 * error is still «in the file», so it is not also reported as missing).
	 */
	checkAll?: (rows: Row[], problem: (message: string, level?: 'error' | 'aviso') => void, all: Row[]) => void;
	/** Rows the check marked to skip (e.g. a pre-filled tarifa left blank). */
	skip?: (r: Row) => boolean;
	sql: (r: Row) => string;
}

/* ── SQL helpers ─────────────────────────────────────────────────────────── */

export function lit(v: Value): string {
	if (v === null) return 'NULL';
	if (typeof v === 'number') return String(v);
	if (typeof v === 'boolean') return v ? 'true' : 'false';
	if (Array.isArray(v)) return `ARRAY[${v.map(lit).join(', ')}]::text[]`;
	return `'${v.replace(/'/g, "''")}'`;
}

/**
 * Update-or-insert one row found by `where`. Only filled values are written:
 * a blank cell keeps what the database has, and an insert leaves the column
 * to its default (payment terms, active flag, cavities…).
 */
export function upsert(table: string, where: string, values: Record<string, string | null>): string {
	const set = Object.entries(values).filter(([, v]) => v !== null) as [string, string][];
	const cols = set.map(([c]) => c).join(', ');
	const vals = set.map(([, v]) => v).join(', ');
	return [
		`UPDATE public.${table} SET ${set.map(([c, v]) => `${c} = ${v}`).join(', ')} WHERE ${where};`,
		`INSERT INTO public.${table} (${cols}) SELECT ${vals} WHERE NOT EXISTS (SELECT 1 FROM public.${table} WHERE ${where});`,
	].join('\n');
}

const asLit = (r: Row, f: string): string | null => (r[f] === null || r[f] === undefined ? null : lit(r[f] as Value));

/**
 * A DO block whose dollar-quote tag does not occur in its body: with a fixed
 * `$$`, a value containing «$$» (a die code is free text) would end the block
 * early and the rest would run as SQL.
 */
export function doBlock(body: string): string {
	let tag = 'md';
	while (body.includes(`$${tag}$`)) tag += '_';
	return `DO $${tag}$ BEGIN ${body} END $${tag}$;`;
}

/** Same name whatever the case: «heidelberg sm 74» must not become a second machine. */
const sameName = (col: string, v: Value) => `lower(${col}) = lower(${lit(v)})`;

/* ── column readers ──────────────────────────────────────────────────────── */

const text = (max: number) => (c: Cell) => readText(c, max);

/** As typed, but it must have the digits of a phone: WhatsApp finds people by it. */
function readPhone(c: Cell): Read<Value> {
	const t = readText(c, 40);
	if (!t.ok || t.value === null) return t;
	const digits = t.value.replace(/\D/g, '').length;
	return digits >= 8 && digits <= 15 ? t : { ok: false, error: `«${t.value}» no parece un teléfono (van 8 a 15 dígitos)` };
}
const num = (o: Parameters<typeof readNumber>[1] = {}) => (c: Cell) => readNumber(c, o);
const int = (min: number, max: number) => (c: Cell) => readNumber(c, { min, max, integer: true });

/** Comuna codes are 5 digits with leading zeros (01101 Iquique); Excel drops them. */
function readComuna(c: Cell): Read<Value> {
	const t = readText(c, 10);
	if (!t.ok || t.value === null) return t;
	const s = t.value.replace(/\D/g, '');
	if (!/^\d{4,5}$/.test(s)) return { ok: false, error: `«${t.value}»: el código de comuna tiene 5 dígitos (ej. 13101)` };
	return { ok: true, value: s.padStart(5, '0') };
}

/* ── choices (Spanish label → stored value) ──────────────────────────────── */

export const COST_CATEGORIES = {
	Impresión: 'impresion',
	Guillotina: 'guillotina',
	Terminaciones: 'terminaciones',
	Papel: 'papel',
	Tinta: 'tinta',
	Planchas: 'planchas',
	'Mano de obra': 'mano_de_obra',
	Energía: 'energia',
	'Gastos generales': 'overhead',
	Tercerizado: 'tercerizado',
} as const;

export const COST_UNITS = { hrs: 'hrs', kg: 'kg', und: 'und', click: 'click', pliego: 'pliego', '%': '%', m2: 'm2' } as const;

export const MACHINE_TYPES = {
	'Prensa offset': 'offset_printer',
	'Impresora digital': 'digital_printer',
	Guillotina: 'guillotine',
	Troqueladora: 'die_cutter',
	'Pre-prensa': 'pre_press',
	Plegadora: 'folder',
	Alzadora: 'collator',
	Corcheteadora: 'stitcher',
	Encuadernadora: 'perfect_binder',
	Laminadora: 'laminator',
	'Taller manual': 'manual_workshop',
	Despacho: 'delivery',
} as const;

export const USAGE_UNITS = { Horas: 'hours', Impresiones: 'impressions', Ciclos: 'cycles', Kilómetros: 'kilometers' } as const;

/** One clean list: staging had «press», «Press» and «Impresión Offset» for one area. */
export const DEPARTMENTS = {
	'Pre-Prensa': 'Pre-Prensa',
	'Impresión Offset': 'Impresión Offset',
	'Impresión Digital': 'Impresión Digital',
	Corte: 'Corte',
	Troquelado: 'Troquelado',
	Terminaciones: 'Terminaciones',
	Bodega: 'Bodega',
	Despacho: 'Despacho',
	Mantención: 'Mantención',
	Comercial: 'Comercial',
	Administración: 'Administración',
	Gerencia: 'Gerencia',
} as const;

export const CONTRACT_TYPES = {
	'Jornada completa': 'full_time',
	'Jornada parcial': 'part_time',
	'Plazo fijo': 'temporary',
	Honorarios: 'contractor',
	Práctica: 'intern',
} as const;

export const DIE_STATUS = { Activo: 'activo', Desgastado: 'desgastado', 'Dado de baja': 'dado_de_baja' } as const;

/** The supplier categories the system ships with (supabase/baseline/03_config.sql). */
export const SUPPLIER_CATEGORIES = [
	'Barnices y adhesivos',
	'Limpieza de oficinas',
	'Logística y transporte',
	'Papeles y cartulinas',
	'Planchas CTP',
	'Químicos / limpieza de máquinas',
	'Repuestos y mantención',
	'Servicios tercerizados',
	'Terminaciones y acabados',
	'Tintas',
] as const;

/* ── tarifas: the keys the engine reads, pre-filled ──────────────────────── */

/** Name, category and unit for every engine key (ENGINE_CATALOG_KEYS). */
export const ENGINE_KEY_ROWS: Record<string, { name: string; category: string; unit: string }> = {
	offset_1c: { name: 'Offset 1 color', category: 'impresion', unit: 'hrs' },
	offset_2c: { name: 'Offset 2 colores', category: 'impresion', unit: 'hrs' },
	offset_4c: { name: 'Offset 4 colores', category: 'impresion', unit: 'hrs' },
	impresion_digital: { name: 'Impresión digital (por clic)', category: 'impresion', unit: 'click' },
	corte_guillotina: { name: 'Corte en guillotina', category: 'guillotina', unit: 'hrs' },
	troquelado: { name: 'Troquelado', category: 'terminaciones', unit: 'hrs' },
	doblado: { name: 'Doblado / plegado', category: 'terminaciones', unit: 'hrs' },
	pegado_automatico: { name: 'Pegado automático', category: 'terminaciones', unit: 'hrs' },
	laminado: { name: 'Laminado', category: 'terminaciones', unit: 'hrs' },
	barniz: { name: 'Barnizado', category: 'terminaciones', unit: 'hrs' },
	relieve: { name: 'Relieve', category: 'terminaciones', unit: 'hrs' },
	perforado: { name: 'Perforado', category: 'terminaciones', unit: 'hrs' },
	hot_stamping: { name: 'Hot stamping', category: 'terminaciones', unit: 'hrs' },
	uv_localizado: { name: 'UV localizado', category: 'terminaciones', unit: 'hrs' },
	numeracion: { name: 'Numeración', category: 'terminaciones', unit: 'hrs' },
	plancha_ctp: { name: 'Plancha CTP', category: 'planchas', unit: 'und' },
	tinta_cmyk: { name: 'Tinta offset CMYK', category: 'tinta', unit: 'kg' },
	operador_prensa: { name: 'Operador de prensa', category: 'mano_de_obra', unit: 'hrs' },
	operador_terminaciones: { name: 'Operador de terminaciones', category: 'mano_de_obra', unit: 'hrs' },
	overhead_general: { name: 'Gastos generales (% sobre el costo)', category: 'overhead', unit: '%' },
};

const tarifas: ListDef = {
	id: 'tarifas',
	title: 'Tarifas (catálogo de costos)',
	owner: 'Dueño / gerencia',
	columns: [
		{ header: 'Clave', field: 'catalog_key', help: 'No la cambies en las filas que vienen llenas: es como el sistema encuentra la tarifa al cotizar y al costear. En filas nuevas, déjala en blanco.', read: text(60) },
		{ header: 'Nombre', field: 'name', required: true, help: 'Cómo se llama en las cotizaciones.', example: 'Offset 4 colores', read: text(120) },
		{ header: 'Categoría', field: 'category', required: true, help: 'Una de la lista.', read: (c) => readChoice(c, COST_CATEGORIES) },
		{ header: 'Unidad', field: 'unit', required: true, help: 'hrs, kg, und, click, pliego, % o m2.', read: (c) => readChoice(c, COST_UNITS) },
		{ header: 'Valor', field: 'unit_cost', help: 'Pesos por unidad (sin IVA). En gastos generales, el porcentaje.', example: '85.000', read: num({ min: 0 }) },
		{ header: 'Activo', field: 'is_active', help: 'sí / no. En blanco = sí.', read: readBool },
		{ header: 'Notas', field: 'notes', help: 'Opcional.', read: text(500) },
	],
	prefill: ENGINE_CATALOG_KEYS.map((k) => ({
		catalog_key: k,
		name: ENGINE_KEY_ROWS[k]?.name ?? k,
		category: ENGINE_KEY_ROWS[k]?.category ?? null,
		unit: ENGINE_KEY_ROWS[k]?.unit ?? null,
		unit_cost: null,
		is_active: null,
		notes: null,
	})),
	key: (r) => (r.catalog_key ? `clave ${r.catalog_key}` : r.name && r.category ? `${r.category} / ${r.name}` : null),
	skip: (r) => r.unit_cost === null && typeof r.catalog_key === 'string' && r.catalog_key in ENGINE_KEY_ROWS,
	check: (r, problem) => {
		const k = r.catalog_key as string | null;
		if (k !== null && !/^[a-z0-9_]+$/.test(k)) problem(`«${k}»: la clave va en minúsculas, números y _`, 'error', 'Clave');
		const engine = k ? ENGINE_KEY_ROWS[k] : undefined;
		if (engine && r.unit !== null && r.unit !== engine.unit) {
			problem(`la clave ${k} el sistema la usa por «${engine.unit}», no por «${r.unit}»`, 'error', 'Unidad');
		}
		if (r.unit_cost === null) {
			if (engine) problem(`${engine.name}: sin valor; se cotizará y costeará con la tarifa supuesta del sistema`, 'aviso', 'Valor');
			else problem('falta el valor', 'error', 'Valor');
		}
	},
	checkAll: (_rows, problem, all) => {
		const present = new Set(all.map((r) => r.catalog_key).filter(Boolean));
		for (const k of ENGINE_CATALOG_KEYS) {
			if (!present.has(k)) problem(`falta la fila de «${ENGINE_KEY_ROWS[k]?.name ?? k}» (clave ${k}): se usará la tarifa supuesta del sistema`, 'aviso');
		}
	},
	sql: (r) => {
		const where = r.catalog_key ? `catalog_key = ${lit(r.catalog_key)}` : `catalog_key IS NULL AND category = ${lit(r.category)} AND ${sameName('name', r.name)}`;
		return upsert('cost_catalog', where, {
			catalog_key: asLit(r, 'catalog_key'),
			name: asLit(r, 'name'),
			category: asLit(r, 'category'),
			unit: asLit(r, 'unit'),
			unit_cost: asLit(r, 'unit_cost'),
			is_active: asLit(r, 'is_active'),
			notes: asLit(r, 'notes'),
		});
	},
};

const clientes: ListDef = {
	id: 'clientes',
	title: 'Clientes',
	owner: 'Comercial',
	columns: [
		{ header: 'Razón social', field: 'name', required: true, help: 'Como aparece en el SII (va en la factura).', example: 'Alimentos del Sur SpA', read: text(100) },
		{ header: 'RUT', field: 'rut', required: true, help: 'Con dígito verificador. Se revisa.', example: '76.543.210-3', read: readRut },
		{ header: 'Giro', field: 'giro', help: 'Hasta 40 caracteres. Sin giro no se le puede facturar.', example: 'Elaboración de alimentos', read: text(40) },
		{ header: 'Código región', field: 'region_code', help: 'Número de la región (13 = Metropolitana). Sin él no se le puede facturar.', example: '13', read: (c) => { const n = readNumber(c, { min: 1, max: 16, integer: true }); return n.ok && n.value !== null ? { ok: true, value: String(n.value) } : n; } },
		{ header: 'Código comuna', field: 'comuna_code', help: 'Código de 5 dígitos del SII (13101 = Santiago). Sin él no se le puede facturar.', example: '13101', read: readComuna },
		{ header: 'Dirección', field: 'address', help: 'Opcional.', read: text(200) },
		{ header: 'Ciudad', field: 'city', help: 'Opcional.', read: text(80) },
		{ header: 'Contacto', field: 'contact_name', help: 'Persona con quien se habla.', read: text(120) },
		{ header: 'Teléfono', field: 'phone', help: 'Opcional.', read: readPhone },
		{ header: 'Correo', field: 'email', help: 'Opcional.', read: readEmail },
		{ header: 'Condición de pago', field: 'payment_terms', help: 'En blanco = 30 días.', example: '30 días', read: text(60) },
		{ header: 'Activo', field: 'is_active', help: 'sí / no. En blanco = sí.', read: readBool },
		{ header: 'Notas', field: 'notes', help: 'Opcional.', read: text(1000) },
	],
	key: (r) => (r.rut ? `RUT ${r.rut}` : null),
	check: (r, problem) => {
		if (r.giro === null) problem('sin giro: carga, pero no se le puede facturar hasta tenerlo', 'aviso', 'Giro');
		if (r.region_code === null) problem('sin región: carga, pero no se le puede facturar', 'aviso', 'Código región');
		if (r.comuna_code === null) problem('sin comuna: carga, pero no se le puede facturar', 'aviso', 'Código comuna');
		if (r.region_code !== null && r.comuna_code !== null && !String(r.comuna_code).startsWith(String(r.region_code).padStart(2, '0'))) {
			problem(`la comuna ${r.comuna_code} no es de la región ${r.region_code}`, 'error', 'Código comuna');
		}
	},
	sql: (r) =>
		upsert('clients', `rut = ${lit(r.rut)}`, {
			name: asLit(r, 'name'),
			rut: asLit(r, 'rut'),
			giro: asLit(r, 'giro'),
			region_code: asLit(r, 'region_code'),
			comuna_code: asLit(r, 'comuna_code'),
			address: asLit(r, 'address'),
			city: asLit(r, 'city'),
			contact_name: asLit(r, 'contact_name'),
			phone: asLit(r, 'phone'),
			email: asLit(r, 'email'),
			payment_terms: asLit(r, 'payment_terms'),
			is_active: asLit(r, 'is_active'),
			notes: asLit(r, 'notes'),
		}),
};

function readCategories(c: Cell): Read<Value> {
	const t = readText(c, 1000);
	if (!t.ok || t.value === null) return t;
	const names = t.value.split(/[;,\n]/).map((s) => s.trim()).filter(Boolean);
	const out: string[] = [];
	for (const n of names) {
		const hit = readChoice(n, Object.fromEntries(SUPPLIER_CATEGORIES.map((s) => [s, s])));
		if (!hit.ok) return { ok: false, error: `«${n}» no es una categoría; van: ${SUPPLIER_CATEGORIES.join(', ')}` };
		out.push(hit.value as string);
	}
	return { ok: true, value: out };
}

const proveedores: ListDef = {
	id: 'proveedores',
	title: 'Proveedores',
	owner: 'Compras / bodega',
	columns: [
		{ header: 'Nombre', field: 'supplier_name', required: true, help: 'Nombre con que se le conoce. No se repite.', example: 'Papeles Andinos', read: text(150) },
		{ header: 'RUT', field: 'rut', help: 'Con dígito verificador. Se revisa.', example: '96.511.460-2', read: readRut },
		{ header: 'Giro', field: 'giro', help: 'Opcional.', read: text(80) },
		{ header: 'Categorías', field: 'categories', help: `Una o varias, separadas por coma: ${SUPPLIER_CATEGORIES.join(', ')}.`, example: 'Papeles y cartulinas, Tintas', read: readCategories },
		{ header: 'Correo', field: 'email', help: 'Opcional.', read: readEmail },
		{ header: 'Teléfono', field: 'phone', help: 'Opcional.', read: text(40) },
		{ header: 'Notas', field: 'notes', help: 'Opcional.', read: text(1000) },
	],
	key: (r) => (r.supplier_name ? `proveedor ${String(r.supplier_name).toLowerCase()}` : null),
	sql: (r) => {
		const cats = r.categories as string[] | null;
		return upsert('supplier_profiles', sameName('supplier_name', r.supplier_name), {
			supplier_name: asLit(r, 'supplier_name'),
			rut: asLit(r, 'rut'),
			giro: asLit(r, 'giro'),
			category_ids: cats && cats.length ? `ARRAY(SELECT id FROM public.supplier_categories WHERE name IN (${cats.map(lit).join(', ')}))` : null,
			email: asLit(r, 'email'),
			phone: asLit(r, 'phone'),
			notes: asLit(r, 'notes'),
		});
	},
};

const maquinas: ListDef = {
	id: 'maquinas',
	title: 'Máquinas',
	owner: 'Jefe de producción',
	columns: [
		{ header: 'Nombre', field: 'name', required: true, help: 'Como la llama el taller. No se repite.', example: 'Heidelberg SM 74', read: text(80) },
		{ header: 'Tipo', field: 'type', required: true, help: `Uno de: ${Object.keys(MACHINE_TYPES).join(', ')}.`, example: 'Prensa offset', read: (c) => readChoice(c, MACHINE_TYPES) },
		{ header: 'Marca', field: 'brand', help: 'Opcional.', read: text(80) },
		{ header: 'Modelo', field: 'model', help: 'Opcional.', read: text(80) },
		{ header: 'N° de serie', field: 'serial_number', help: 'Opcional.', read: text(80) },
		{ header: 'Año', field: 'year_manufactured', help: 'Año de fabricación.', read: int(1900, 2100) },
		{ header: 'Ubicación', field: 'location', help: 'Dónde está en la planta.', read: text(80) },
		{ header: 'Colores', field: 'colors', help: 'Cuerpos de impresión (1 a 12). Sólo prensas.', read: int(1, 12) },
		{ header: 'Velocidad nominal (pliegos/h)', field: 'nominal_speed_sheets_hr', help: 'La del fabricante.', read: int(0, 100000) },
		{ header: 'Velocidad real (pliegos/h)', field: 'optimal_speed_sheets_hr', help: 'La que se logra en un trabajo normal. Se usa para estimar horas.', read: int(0, 100000) },
		{ header: 'Ajuste (minutos)', field: 'ajuste_minutes', help: 'Tiempo de preparación típico por trabajo (0 a 600).', read: int(0, 600) },
		{ header: 'Ancho máximo (mm)', field: 'max_print_width_mm', help: 'Pliego más ancho que acepta.', read: num({ min: 0 }) },
		{ header: 'Alto máximo (mm)', field: 'max_print_height_mm', help: 'Pliego más alto que acepta.', read: num({ min: 0 }) },
		{ header: 'Potencia (kW)', field: 'power_kw', help: 'Para el costo de energía.', read: num({ min: 0 }) },
		{ header: 'Unidad de uso', field: 'usage_unit', help: 'Cómo se mide su desgaste: Horas, Impresiones, Ciclos o Kilómetros. En blanco = Horas.', read: (c) => readChoice(c, USAGE_UNITS) },
		{ header: 'Descripción', field: 'description', help: 'Opcional.', read: text(500) },
	],
	key: (r) => (r.name ? `máquina ${String(r.name).toLowerCase()}` : null),
	check: (r, problem) => {
		const n = r.nominal_speed_sheets_hr as number | null;
		const o = r.optimal_speed_sheets_hr as number | null;
		if (n !== null && o !== null && o > n) problem(`la velocidad real (${o}) es mayor que la nominal (${n})`, 'aviso', 'Velocidad real (pliegos/h)');
		if (r.type === 'offset_printer' && r.colors === null) problem('una prensa offset sin colores: se cotizará como 1 color', 'aviso', 'Colores');
	},
	sql: (r) =>
		upsert('machines', sameName('name', r.name), {
			name: asLit(r, 'name'),
			type: r.type === null ? null : `${lit(r.type)}::machine_type`,
			brand: asLit(r, 'brand'),
			model: asLit(r, 'model'),
			serial_number: asLit(r, 'serial_number'),
			year_manufactured: asLit(r, 'year_manufactured'),
			location: asLit(r, 'location'),
			colors: asLit(r, 'colors'),
			nominal_speed_sheets_hr: asLit(r, 'nominal_speed_sheets_hr'),
			optimal_speed_sheets_hr: asLit(r, 'optimal_speed_sheets_hr'),
			ajuste_minutes: asLit(r, 'ajuste_minutes'),
			max_print_width_mm: asLit(r, 'max_print_width_mm'),
			max_print_height_mm: asLit(r, 'max_print_height_mm'),
			power_kw: asLit(r, 'power_kw'),
			usage_unit: r.usage_unit === null ? null : `${lit(r.usage_unit)}::machine_usage_unit`,
			description: asLit(r, 'description'),
		}),
};

const personal: ListDef = {
	id: 'personal',
	title: 'Personal',
	owner: 'Recursos humanos / gerencia',
	columns: [
		{ header: 'Código', field: 'employee_code', required: true, help: 'Código único de la persona. No se repite ni se cambia.', example: 'EMP-001', read: text(30) },
		{ header: 'Nombre completo', field: 'full_name', required: true, help: 'Nombre y apellidos.', read: text(120) },
		{ header: 'Área', field: 'department', required: true, help: `Una de: ${Object.keys(DEPARTMENTS).join(', ')}.`, read: (c) => readChoice(c, DEPARTMENTS) },
		{ header: 'Credencial', field: 'badge_code', help: 'Código de la credencial o tarjeta, si tiene. No se repite.', read: text(30) },
		{ header: 'Fecha de ingreso', field: 'hire_date', help: 'Como 15-03-2024. Es el inicio del contrato.', read: readDate },
		{ header: 'Correo', field: 'email', help: 'Opcional.', read: readEmail },
		{ header: 'Teléfono', field: 'phone', help: 'Su celular, como quieras escribirlo (+56 9 1234 5678). Con él el sistema reconoce sus reportes por WhatsApp: no lo repitas entre dos personas.', read: readPhone },
		{ header: 'Contacto de emergencia', field: 'emergency_contact_name', help: 'Opcional.', read: text(120) },
		{ header: 'Teléfono de emergencia', field: 'emergency_contact_phone', help: 'Opcional.', read: readPhone },
		{ header: 'Tipo de contrato', field: 'contract_type', help: `Uno de: ${Object.keys(CONTRACT_TYPES).join(', ')}. Con él se crea el contrato (desde la fecha de ingreso).`, read: (c) => readChoice(c, CONTRACT_TYPES) },
		{ header: 'Horas semanales', field: 'base_hours_per_week', help: 'Las del contrato. En blanco = 40.', read: num({ min: 1, max: 45 }) },
		{ header: 'Valor hora', field: 'hourly_rate', help: 'Pesos por hora trabajada. Es lo que cuesta la mano de obra de cada pasada.', example: '6.500', read: num({ min: 0 }) },
		{ header: 'Valor hora desde', field: 'rate_from', help: 'Desde cuándo rige ese valor (15-03-2024).', read: readDate },
	],
	key: (r) => (r.employee_code ? `código ${r.employee_code}` : null),
	check: (r, problem) => {
		if (r.contract_type !== null && r.hire_date === null) problem('para crear el contrato hace falta la fecha de ingreso', 'error', 'Fecha de ingreso');
		if (r.hourly_rate !== null && r.rate_from === null) problem('falta desde cuándo rige el valor hora', 'error', 'Valor hora desde');
		if (r.hourly_rate === null && r.rate_from !== null) problem('hay fecha pero no valor hora', 'error', 'Valor hora');
		if (r.hourly_rate === null) problem('sin valor hora: sus horas en las pasadas costarán $0', 'aviso', 'Valor hora');
		if (r.hire_date !== null && r.rate_from !== null && String(r.rate_from) < String(r.hire_date)) {
			problem('el valor hora empieza antes del ingreso', 'aviso', 'Valor hora desde');
		}
	},
	checkAll: (rows, problem) => {
		const seen = new Map<string, string>();
		for (const r of rows) {
			const b = r.badge_code as string | null;
			if (!b) continue;
			if (seen.has(b)) problem(`la credencial ${b} está en ${seen.get(b)} y en ${r.employee_code}`, 'error');
			seen.set(b, String(r.employee_code));
		}
	},
	sql: (r) => {
		const emp = `(SELECT id FROM public.employees WHERE employee_code = ${lit(r.employee_code)})`;
		const out = [
			upsert('employees', `employee_code = ${lit(r.employee_code)}`, {
				employee_code: asLit(r, 'employee_code'),
				full_name: asLit(r, 'full_name'),
				department: asLit(r, 'department'),
				badge_code: asLit(r, 'badge_code'),
				hire_date: r.hire_date === null ? null : `${lit(r.hire_date)}::date`,
				email: asLit(r, 'email'),
				phone: asLit(r, 'phone'),
				emergency_contact_name: asLit(r, 'emergency_contact_name'),
				emergency_contact_phone: asLit(r, 'emergency_contact_phone'),
			}),
		];
		if (r.contract_type !== null && r.hire_date !== null) {
			// A changed hire date must not add a second, overlapping contract.
			out.push(
				doBlock(
					`IF EXISTS (SELECT 1 FROM public.employment_contracts WHERE employee_id = ${emp} AND start_date <> ${lit(r.hire_date)}::date) ` +
						`AND NOT EXISTS (SELECT 1 FROM public.employment_contracts WHERE employee_id = ${emp} AND start_date = ${lit(r.hire_date)}::date) THEN ` +
						`RAISE EXCEPTION '%: ya tiene un contrato con otra fecha de inicio; un cambio de fecha de ingreso se corrige en la app (Personas), no en la planilla', ${lit(r.employee_code)}; END IF;`,
				),
			);
			out.push(
				upsert('employment_contracts', `employee_id = ${emp} AND start_date = ${lit(r.hire_date)}::date`, {
					employee_id: emp,
					contract_type: `${lit(r.contract_type)}::employment_contract_type`,
					start_date: `${lit(r.hire_date)}::date`,
					base_hours_per_week: asLit(r, 'base_hours_per_week'),
				}),
			);
		}
		if (r.hourly_rate !== null && r.rate_from !== null) {
			out.push(
				upsert('compensation_rates', `employee_id = ${emp} AND effective_from = ${lit(r.rate_from)}::date`, {
					employee_id: emp,
					effective_from: `${lit(r.rate_from)}::date`,
					hourly_rate: asLit(r, 'hourly_rate'),
				}),
			);
		}
		return out.join('\n');
	},
};

const troqueles: ListDef = {
	id: 'troqueles',
	title: 'Troqueles',
	owner: 'Jefe de producción',
	columns: [
		{ header: 'Código', field: 'code', required: true, help: 'El que está escrito en el troquel. No se repite.', example: 'T-0142', read: text(40) },
		{ header: 'Nombre', field: 'name', required: true, help: 'Qué corta.', example: 'Estuche 12x8x4', read: text(120) },
		{ header: 'Tipo de producto', field: 'product_type', help: 'Estuche, caja, etiqueta…', read: text(80) },
		{ header: 'Ancho (cm)', field: 'width_cm', help: 'Opcional.', read: num({ min: 0 }) },
		{ header: 'Alto (cm)', field: 'height_cm', help: 'Opcional.', read: num({ min: 0 }) },
		{ header: 'Cavidades', field: 'cavities', help: 'Piezas por golpe. En blanco = 1.', read: int(1, 500) },
		{ header: 'Ubicación', field: 'shelf_location', help: 'Estante / casillero.', read: text(60) },
		{ header: 'RUT del cliente', field: 'client_rut', help: 'Si es de un cliente. Tiene que estar en la planilla de clientes (o ya en el sistema).', read: readRut },
		{ header: 'Exclusivo del cliente', field: 'exclusive', help: 'sí / no. Si es sí, va el RUT del cliente.', read: readBool },
		{ header: 'Costo de compra', field: 'acquisition_cost', help: 'Pesos.', read: num({ min: 0 }) },
		{ header: 'Fecha de compra', field: 'acquired_on', help: 'Como 15-03-2024.', read: readDate },
		{ header: 'Estado', field: 'status', help: 'Activo, Desgastado o Dado de baja. En blanco = Activo.', read: (c) => readChoice(c, DIE_STATUS) },
		{ header: 'Notas', field: 'notes', help: 'Opcional.', read: text(1000) },
	],
	key: (r) => (r.code ? `troquel ${r.code}` : null),
	check: (r, problem) => {
		if (r.exclusive === true && r.client_rut === null) problem('exclusivo, pero sin RUT del cliente', 'error', 'RUT del cliente');
	},
	sql: (r) => {
		const out: string[] = [];
		if (r.client_rut !== null) {
			// The client must exist by the time this runs (clientes loads first).
			out.push(
				doBlock(
					`IF NOT EXISTS (SELECT 1 FROM public.clients WHERE rut = ${lit(r.client_rut)}) THEN ` +
						`RAISE EXCEPTION 'Troquel %: no hay un cliente con RUT %', ${lit(r.code)}, ${lit(r.client_rut)}; END IF;`,
				),
			);
		}
		out.push(
			upsert('dies', `code = ${lit(r.code)}`, {
				code: asLit(r, 'code'),
				name: asLit(r, 'name'),
				product_type: asLit(r, 'product_type'),
				width_cm: asLit(r, 'width_cm'),
				height_cm: asLit(r, 'height_cm'),
				cavities: asLit(r, 'cavities'),
				shelf_location: asLit(r, 'shelf_location'),
				client_id: r.client_rut === null ? null : `(SELECT id FROM public.clients WHERE rut = ${lit(r.client_rut)})`,
				exclusive: asLit(r, 'exclusive'),
				acquisition_cost: asLit(r, 'acquisition_cost'),
				acquired_on: r.acquired_on === null ? null : `${lit(r.acquired_on)}::date`,
				status: asLit(r, 'status'),
				notes: asLit(r, 'notes'),
			}),
		);
		return out.join('\n');
	},
};

/** In load order: a troquel needs its client, a contract needs its person. */
export const LISTS: ListDef[] = [tarifas, clientes, proveedores, maquinas, personal, troqueles];

export const listById = (id: string) => LISTS.find((l) => l.id === id);
