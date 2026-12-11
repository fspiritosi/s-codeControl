-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateExtension
CREATE EXTENSION IF NOT EXISTS "pg_cron" WITH SCHEMA "public";
CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA "public";

-- CreateEnum
CREATE TYPE "affiliate_status_enum" AS ENUM ('Dentro de convenio', 'Fuera de convenio');

-- CreateEnum
CREATE TYPE "condition_enum" AS ENUM ('operativo', 'no operativo', 'en reparación', 'operativo condicionado');

-- CreateEnum
CREATE TYPE "daily_report_status" AS ENUM ('pendiente', 'ejecutado', 'reprogramado', 'cancelado');

-- CreateEnum
CREATE TYPE "document_applies" AS ENUM ('Persona', 'Equipos', 'Empresa');

-- CreateEnum
CREATE TYPE "document_type_enum" AS ENUM ('DNI', 'LE', 'LC', 'PASAPORTE');

-- CreateEnum
CREATE TYPE "gender_enum" AS ENUM ('Masculino', 'Femenino', 'No Declarado');

-- CreateEnum
CREATE TYPE "hse_doc_status" AS ENUM ('pendiente', 'aceptado', 'rechazado', 'pending');

-- CreateEnum
CREATE TYPE "level_of_education_enum" AS ENUM ('Primario', 'Secundario', 'Terciario', 'Universitario', 'PosGrado');

-- CreateEnum
CREATE TYPE "marital_status_enum" AS ENUM ('Casado', 'Soltero', 'Divorciado', 'Viudo', 'Separado');

-- CreateEnum
CREATE TYPE "modulos" AS ENUM ('empresa', 'empleados', 'equipos', 'documentación', 'mantenimiento', 'dashboard', 'ayuda', 'operaciones', 'formularios', 'proveedores', 'almacenes', 'compras', 'tesoreria');

-- CreateEnum
CREATE TYPE "nationality_enum" AS ENUM ('Argentina', 'Extranjero');

-- CreateEnum
CREATE TYPE "notification_categories" AS ENUM ('vencimiento', 'noticia', 'advertencia', 'aprobado', 'rechazado');

-- CreateEnum
CREATE TYPE "reason_for_termination_enum" AS ENUM ('Despido sin causa', 'Renuncia', 'Despido con causa', 'Acuerdo de partes', 'Fin de contrato', 'Fallecimiento');

-- CreateEnum
CREATE TYPE "repair_state" AS ENUM ('Pendiente', 'Esperando repuestos', 'En reparación', 'Finalizado', 'Rechazado', 'Cancelado', 'Programado');

-- CreateEnum
CREATE TYPE "roles_enum" AS ENUM ('Externo', 'Auditor');

-- CreateEnum
CREATE TYPE "state" AS ENUM ('presentado', 'rechazado', 'aprobado', 'vencido', 'pendiente');

-- CreateEnum
CREATE TYPE "status_type" AS ENUM ('Avalado', 'No avalado', 'Incompleto', 'Completo', 'Completo con doc vencida');

-- CreateEnum
CREATE TYPE "training_status" AS ENUM ('Borrador', 'Archivado', 'Publicado', 'Cerrada');

-- CreateEnum
CREATE TYPE "training_topic" AS ENUM ('SEGURIDAD_VIAL', 'SEGURIDAD_HIGIENE', 'SALUD', 'MEDIO_AMBIENTE');

-- CreateEnum
CREATE TYPE "training_evaluation_method" AS ENUM ('ESCRITA_ORAL', 'ENCUESTA_AUDITORIA', 'SUPERVISION_INSPECCION', 'EVALUACION_DESEMPENO');

-- CreateEnum
CREATE TYPE "expense_status" AS ENUM ('DRAFT', 'CONFIRMED', 'PARTIAL_PAID', 'PAID', 'CANCELLED');

-- CreateEnum
CREATE TYPE "vtv_appointment_status" AS ENUM ('pendiente', 'orden_solicitada', 'realizada', 'cancelada');

-- CreateEnum
CREATE TYPE "type_of_maintenance_ENUM" AS ENUM ('Correctivo', 'Preventivo');

-- CreateEnum
CREATE TYPE "product_status" AS ENUM ('ACTIVE', 'INACTIVE', 'DISCONTINUED');

-- CreateEnum
CREATE TYPE "product_type" AS ENUM ('PRODUCT', 'SERVICE', 'RAW_MATERIAL', 'CONSUMABLE');

-- CreateEnum
CREATE TYPE "product_purchase_sale_type" AS ENUM ('PURCHASE', 'PURCHASE_SALE');

-- CreateEnum
CREATE TYPE "supplier_tax_condition" AS ENUM ('RESPONSABLE_INSCRIPTO', 'MONOTRIBUTISTA', 'EXENTO', 'NO_RESPONSABLE', 'CONSUMIDOR_FINAL');

-- CreateEnum
CREATE TYPE "supplier_status" AS ENUM ('ACTIVE', 'INACTIVE', 'BLOCKED');

-- CreateEnum
CREATE TYPE "supplier_account_type" AS ENUM ('CHECKING', 'SAVINGS');

-- CreateEnum
CREATE TYPE "supplier_check_type" AS ENUM ('COMMON', 'DEFERRED', 'ELECTRONIC');

-- CreateEnum
CREATE TYPE "warehouse_type" AS ENUM ('MAIN', 'BRANCH', 'TRANSIT', 'VIRTUAL');

-- CreateEnum
CREATE TYPE "stock_movement_type" AS ENUM ('PURCHASE', 'SALE', 'ADJUSTMENT', 'TRANSFER_OUT', 'TRANSFER_IN', 'RETURN', 'PRODUCTION', 'LOSS', 'WITHDRAWAL');

-- CreateEnum
CREATE TYPE "withdrawal_order_status" AS ENUM ('DRAFT', 'PENDING_APPROVAL', 'APPROVED', 'COMPLETED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "discount_type" AS ENUM ('PERCENTAGE', 'FIXED');

-- CreateEnum
CREATE TYPE "voucher_type" AS ENUM ('FACTURA_A', 'FACTURA_B', 'FACTURA_C', 'NOTA_CREDITO_A', 'NOTA_CREDITO_B', 'NOTA_CREDITO_C', 'NOTA_DEBITO_A', 'NOTA_DEBITO_B', 'NOTA_DEBITO_C', 'RECIBO');

-- CreateEnum
CREATE TYPE "purchase_order_status" AS ENUM ('DRAFT', 'PENDING_APPROVAL', 'APPROVED', 'PARTIALLY_RECEIVED', 'COMPLETED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "purchase_order_invoicing_status" AS ENUM ('NOT_INVOICED', 'PARTIALLY_INVOICED', 'FULLY_INVOICED');

-- CreateEnum
CREATE TYPE "purchase_order_installment_status" AS ENUM ('PENDING', 'INVOICED', 'PAID');

-- CreateEnum
CREATE TYPE "purchase_invoice_status" AS ENUM ('DRAFT', 'CONFIRMED', 'PAID', 'PARTIAL_PAID', 'CANCELLED');

-- CreateEnum
CREATE TYPE "receiving_note_status" AS ENUM ('DRAFT', 'CONFIRMED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "purchase_invoice_receiving_status" AS ENUM ('NOT_RECEIVED', 'PARTIALLY_RECEIVED', 'FULLY_RECEIVED');

-- CreateEnum
CREATE TYPE "cash_register_status" AS ENUM ('ACTIVE', 'INACTIVE');

-- CreateEnum
CREATE TYPE "session_status" AS ENUM ('OPEN', 'CLOSED');

-- CreateEnum
CREATE TYPE "cash_movement_type" AS ENUM ('OPENING', 'CLOSING', 'INCOME', 'EXPENSE', 'ADJUSTMENT');

-- CreateEnum
CREATE TYPE "bank_account_type" AS ENUM ('CHECKING', 'SAVINGS', 'CREDIT', 'CASH', 'VIRTUAL_WALLET');

-- CreateEnum
CREATE TYPE "bank_account_status" AS ENUM ('ACTIVE', 'INACTIVE', 'CLOSED');

-- CreateEnum
CREATE TYPE "bank_movement_type" AS ENUM ('DEPOSIT', 'WITHDRAWAL', 'TRANSFER_IN', 'TRANSFER_OUT', 'CHECK', 'DEBIT', 'FEE', 'INTEREST');

-- CreateEnum
CREATE TYPE "payment_method" AS ENUM ('CASH', 'CHECK', 'TRANSFER', 'DEBIT_CARD', 'CREDIT_CARD', 'ACCOUNT', 'DEBIN_CREDIN', 'AUTOMATIC_DEBIT');

-- CreateEnum
CREATE TYPE "payment_order_status" AS ENUM ('DRAFT', 'CONFIRMED', 'PAID', 'CANCELLED');

-- CreateEnum
CREATE TYPE "check_type" AS ENUM ('OWN', 'THIRD_PARTY');

-- CreateEnum
CREATE TYPE "check_status" AS ENUM ('PORTFOLIO', 'DEPOSITED', 'CLEARED', 'REJECTED', 'ENDORSED', 'DELIVERED', 'CASHED', 'VOIDED');

-- CreateEnum
CREATE TYPE "tax_kind" AS ENUM ('RETENTION', 'PERCEPTION');

-- CreateEnum
CREATE TYPE "tax_scope" AS ENUM ('NATIONAL', 'PROVINCIAL', 'MUNICIPAL');

-- CreateEnum
CREATE TYPE "tax_calculation_base" AS ENUM ('NET', 'TOTAL', 'VAT');

-- CreateEnum
CREATE TYPE "tipo_concepto_cct" AS ENUM ('remunerativo', 'no_remunerativo', 'descuento', 'aporte_patronal', 'provision', 'prevision', 'ausentismo');

-- CreateEnum
CREATE TYPE "ambito_concepto_cct" AS ENUM ('mod_servicio', 'liquidacion');

-- CreateEnum
CREATE TYPE "clase_calculo_concepto" AS ENUM ('FIJO_GLOBAL', 'FIJO_POR_CATEGORIA', 'PCT_CONCEPTO', 'PCT_SUMA_CONCEPTOS', 'POR_ANTIGUEDAD_VALOR', 'POR_ANTIGUEDAD_PCT', 'POR_UNIDAD');

-- CreateEnum
CREATE TYPE "tipo_indice_polinomico" AS ENUM ('cct', 'ipim_34', 'gasoil_g3', 'ipim_ng', 'custom');

-- CreateEnum
CREATE TYPE "estado_liquidacion" AS ENUM ('borrador', 'confirmada', 'pagada');

-- CreateEnum
CREATE TYPE "clase_item_costo" AS ENUM ('ACCESORIO', 'MANTENIMIENTO');

-- CreateEnum
CREATE TYPE "clase_calculo_concepto_equipo" AS ENUM ('FIJO', 'PCT_VALOR_EQUIPO', 'PCT_CONCEPTO', 'PCT_SUMA_CONCEPTOS', 'POR_KM');

-- CreateEnum
CREATE TYPE "base_valor_equipo" AS ENUM ('VALOR_COMPRA', 'VALOR_COMPRA_MAS_ACCESORIOS', 'VALOR_RESIDUAL');

-- CreateEnum
CREATE TYPE "customer_tax_condition" AS ENUM ('RESPONSABLE_INSCRIPTO', 'MONOTRIBUTO', 'EXENTO', 'CONSUMIDOR_FINAL', 'NO_RESPONSABLE');

-- CreateEnum
CREATE TYPE "sales_invoice_status" AS ENUM ('DRAFT', 'CONFIRMED', 'PARTIAL_PAID', 'PAID', 'CANCELLED');

-- CreateEnum
CREATE TYPE "receipt_status" AS ENUM ('DRAFT', 'CONFIRMED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "sales_payment_method" AS ENUM ('CASH', 'CHECK', 'ECHEQ', 'TRANSFER', 'DEBIT_CARD', 'CREDIT_CARD', 'OTHER');

-- CreateEnum
CREATE TYPE "withholding_tax_type" AS ENUM ('IVA', 'GANANCIAS', 'IIBB', 'SUSS', 'OTHER');

-- CreateEnum
CREATE TYPE "torque_sheet_format" AS ENUM ('LIGHT', 'BUS');

-- CreateEnum
CREATE TYPE "torque_bolt_condition" AS ENUM ('DRY', 'LUBRICATED');

-- CreateTable
CREATE TABLE "provinces" (
    "id" BIGSERIAL NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT NOT NULL,

    CONSTRAINT "provinces_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cities" (
    "id" BIGSERIAL NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "province_id" BIGINT NOT NULL,
    "name" TEXT NOT NULL,

    CONSTRAINT "cities_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "countries" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT NOT NULL,

    CONSTRAINT "countries_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "roles" (
    "id" BIGSERIAL NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT NOT NULL,
    "is_active" BOOLEAN DEFAULT true,
    "intern" BOOLEAN DEFAULT false,
    "is_system" BOOLEAN NOT NULL DEFAULT false,
    "description" TEXT,
    "company_id" UUID,

    CONSTRAINT "roles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "permissions" (
    "id" BIGSERIAL NOT NULL,
    "code" TEXT NOT NULL,
    "module" TEXT,
    "action" TEXT NOT NULL,
    "description" TEXT,
    "is_system" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "permissions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "role_permissions" (
    "role_id" BIGINT NOT NULL,
    "permission_id" BIGINT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "role_permissions_pkey" PRIMARY KEY ("role_id","permission_id")
);

-- CreateTable
CREATE TABLE "user_roles" (
    "profile_id" UUID NOT NULL,
    "company_id" UUID NOT NULL,
    "role_id" BIGINT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "created_by" UUID,

    CONSTRAINT "user_roles_pkey" PRIMARY KEY ("profile_id","company_id","role_id")
);

-- CreateTable
CREATE TABLE "notification_types" (
    "code" TEXT NOT NULL,
    "title_template" TEXT NOT NULL,
    "description_template" TEXT,
    "category" "notification_categories",
    "required_permission_code" TEXT,
    "link_template" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "is_system" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "notification_types_pkey" PRIMARY KEY ("code")
);

-- CreateTable
CREATE TABLE "notification_recipients" (
    "notification_id" UUID NOT NULL,
    "profile_id" UUID NOT NULL,
    "read_at" TIMESTAMPTZ,
    "dismissed_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "notification_recipients_pkey" PRIMARY KEY ("notification_id","profile_id")
);

-- CreateTable
CREATE TABLE "profile" (
    "id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "credential_id" UUID,
    "email" TEXT,
    "avatar" TEXT,
    "fullname" TEXT,
    "role" TEXT,
    "modulos" "modulos"[],
    "password_hash" TEXT,
    "email_verified_at" TIMESTAMPTZ(6),
    "last_sign_in_at" TIMESTAMPTZ(6),
    "cuil" TEXT,
    "phone" TEXT,
    "metadata" JSONB NOT NULL DEFAULT '{}',

    CONSTRAINT "profile_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "auth_tokens" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "profile_id" UUID NOT NULL,
    "type" TEXT NOT NULL,
    "token_hash" TEXT NOT NULL,
    "expires_at" TIMESTAMPTZ(6) NOT NULL,
    "used_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "auth_tokens_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "company" (
    "id" UUID NOT NULL DEFAULT uuid_generate_v4(),
    "company_name" VARCHAR(255) NOT NULL,
    "description" TEXT NOT NULL,
    "website" VARCHAR(255),
    "contact_email" VARCHAR(255) NOT NULL,
    "contact_phone" VARCHAR(20) NOT NULL,
    "address" VARCHAR(255) NOT NULL,
    "city" BIGINT NOT NULL,
    "country" VARCHAR(100) NOT NULL,
    "industry" TEXT NOT NULL,
    "company_logo" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "company_cuit" TEXT NOT NULL,
    "province_id" BIGINT,
    "owner_id" UUID,
    "by_defect" BOOLEAN DEFAULT false,
    "company_group_id" UUID,

    CONSTRAINT "company_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pdf_settings" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "header_text" TEXT,
    "footer_text" TEXT,
    "signature_image_url" TEXT,
    "signed_pdf_keys" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pdf_settings_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pdf_email_settings" (
    "company_id" UUID NOT NULL,
    "pdf_key" TEXT NOT NULL,
    "from_email" TEXT NOT NULL,
    "from_name" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pdf_email_settings_pkey" PRIMARY KEY ("company_id","pdf_key")
);

-- CreateTable
CREATE TABLE "company_groups" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "company_groups_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "industry_type" (
    "id" BIGSERIAL NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT,
    "is_active" BOOLEAN DEFAULT true,

    CONSTRAINT "industry_type_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "hierarchy" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT NOT NULL,
    "is_active" BOOLEAN DEFAULT true,
    "company_id" UUID,

    CONSTRAINT "hierarchy_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "employees" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "picture" TEXT NOT NULL,
    "nationality" "nationality_enum" NOT NULL,
    "lastname" TEXT NOT NULL,
    "firstname" TEXT NOT NULL,
    "cuil" TEXT NOT NULL,
    "document_type" "document_type_enum" NOT NULL,
    "document_number" TEXT NOT NULL,
    "birthplace" UUID NOT NULL,
    "gender" "gender_enum",
    "marital_status" "marital_status_enum",
    "level_of_education" "level_of_education_enum",
    "street" TEXT NOT NULL,
    "street_number" TEXT NOT NULL,
    "province" BIGINT NOT NULL,
    "postal_code" TEXT,
    "phone" TEXT NOT NULL,
    "email" TEXT,
    "file" TEXT NOT NULL,
    "normal_hours" TEXT,
    "date_of_admission" DATE NOT NULL,
    "affiliate_status" "affiliate_status_enum",
    "company_position" TEXT,
    "city" BIGINT NOT NULL,
    "hierarchical_position" UUID,
    "workflow_diagram" UUID,
    "type_of_contract" TEXT NOT NULL,
    "allocated_to" UUID[],
    "company_id" UUID,
    "is_active" BOOLEAN DEFAULT true,
    "reason_for_termination" "reason_for_termination_enum",
    "termination_date" DATE,
    "status" "status_type" DEFAULT 'No avalado',
    "born_date" TEXT,
    "category_id" UUID,
    "covenants_id" UUID,
    "guild_id" UUID,

    CONSTRAINT "employees_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "companies_employees" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "employee_id" UUID NOT NULL,
    "company_id" UUID,

    CONSTRAINT "companies_employees_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "brand_vehicles" (
    "id" BIGSERIAL NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT,
    "company_id" UUID,
    "is_active" BOOLEAN DEFAULT true,

    CONSTRAINT "brand_vehicles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "model_vehicles" (
    "id" BIGSERIAL NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT,
    "brand" BIGINT,
    "is_active" BOOLEAN DEFAULT true,
    "company_id" UUID,

    CONSTRAINT "model_vehicles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "types_of_vehicles" (
    "id" BIGSERIAL NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT,
    "is_active" BOOLEAN DEFAULT true,

    CONSTRAINT "types_of_vehicles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "type" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT NOT NULL,
    "company_id" UUID,
    "is_active" BOOLEAN DEFAULT true,

    CONSTRAINT "type_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "vehicles" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "picture" TEXT NOT NULL,
    "type_of_vehicle" BIGINT NOT NULL,
    "domain" TEXT,
    "chassis" TEXT,
    "engine" TEXT NOT NULL,
    "serie" TEXT,
    "intern_number" TEXT NOT NULL,
    "year" TEXT NOT NULL,
    "brand" BIGINT NOT NULL,
    "model" BIGINT NOT NULL,
    "is_active" BOOLEAN DEFAULT true,
    "termination_date" DATE,
    "reason_for_termination" TEXT,
    "user_id" UUID,
    "company_id" UUID,
    "type" UUID NOT NULL,
    "status" "status_type" DEFAULT 'No avalado',
    "allocated_to" UUID[],
    "kilometer" TEXT,
    "condition" "condition_enum",

    CONSTRAINT "vehicles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "work-diagram" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT NOT NULL,
    "is_active" BOOLEAN DEFAULT true,
    "company_id" UUID,

    CONSTRAINT "work-diagram_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "types_of_contracts" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "company_id" UUID,

    CONSTRAINT "types_of_contracts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "document_types" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT NOT NULL,
    "applies" "document_applies" NOT NULL,
    "multiresource" BOOLEAN NOT NULL,
    "mandatory" BOOLEAN NOT NULL,
    "explired" BOOLEAN NOT NULL,
    "special" BOOLEAN NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "description" TEXT,
    "company_id" UUID,
    "private" BOOLEAN,
    "is_it_montlhy" BOOLEAN,
    "down_document" BOOLEAN,
    "conditions" JSONB[],
    "is_vtv" BOOLEAN DEFAULT false,

    CONSTRAINT "document_types_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "documents_employees" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "id_document_types" UUID,
    "validity" TEXT,
    "state" "state" NOT NULL DEFAULT 'pendiente',
    "is_active" BOOLEAN DEFAULT true,
    "user_id" UUID,
    "applies" UUID,
    "deny_reason" TEXT,
    "document_path" TEXT,
    "period" TEXT,

    CONSTRAINT "documents_employees_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "documents_employees_logs" (
    "id" SERIAL NOT NULL,
    "documents_employees_id" UUID NOT NULL,
    "modified_by" UUID NOT NULL,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "documents_employees_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "documents_equipment" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "id_document_types" UUID,
    "applies" UUID,
    "validity" TEXT,
    "state" "state" DEFAULT 'pendiente',
    "is_active" BOOLEAN DEFAULT true,
    "user_id" UUID,
    "deny_reason" TEXT,
    "document_path" TEXT,
    "period" TEXT,

    CONSTRAINT "documents_equipment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "vtv_appointments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "vehicle_id" UUID NOT NULL,
    "document_equipment_id" UUID,
    "appointment_date" DATE NOT NULL,
    "document_validity" DATE,
    "status" "vtv_appointment_status" NOT NULL DEFAULT 'pendiente',
    "has_verification_order" BOOLEAN NOT NULL DEFAULT false,
    "has_verification_appointment" BOOLEAN NOT NULL DEFAULT false,
    "notes" TEXT,
    "created_by" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "vtv_appointments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "alert_acknowledgements" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "alert_key" TEXT NOT NULL,
    "alert_type" TEXT NOT NULL,
    "label" TEXT,
    "reviewed_by" UUID NOT NULL,
    "reviewed_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "alert_acknowledgements_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "documents_equipment_logs" (
    "id" SERIAL NOT NULL,
    "documents_equipment_id" UUID NOT NULL,
    "modified_by" UUID NOT NULL,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "documents_equipment_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "documents_company" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "id_document_types" UUID,
    "applies" UUID NOT NULL,
    "validity" TEXT,
    "state" "state" NOT NULL DEFAULT 'pendiente',
    "is_active" BOOLEAN DEFAULT true,
    "user_id" UUID,
    "deny_reason" TEXT,
    "document_path" TEXT,
    "period" TEXT,

    CONSTRAINT "documents_company_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notifications" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "title" TEXT,
    "description" TEXT,
    "category" "notification_categories",
    "company_id" UUID,
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "document_id" UUID,
    "reference" TEXT,
    "notification_type_code" TEXT,
    "metadata" JSONB NOT NULL DEFAULT '{}',
    "dedupe_key" TEXT,
    "link" TEXT,

    CONSTRAINT "notifications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "share_company_users" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "profile_id" UUID,
    "company_id" UUID,
    "role" TEXT,
    "customer_id" UUID,
    "modules" "modulos"[],

    CONSTRAINT "share_company_users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "contractors" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT NOT NULL,

    CONSTRAINT "contractors_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "contractor_employee" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "employee_id" UUID,
    "contractor_id" UUID,

    CONSTRAINT "contractor_employee_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "contractor_equipment" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "equipment_id" UUID,
    "contractor_id" UUID,

    CONSTRAINT "contractor_equipment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "customers" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT NOT NULL,
    "cuit" BIGINT NOT NULL,
    "company_id" UUID NOT NULL,
    "address" TEXT,
    "client_email" TEXT,
    "client_phone" BIGINT,
    "is_active" BOOLEAN DEFAULT true,
    "reason_for_termination" TEXT,
    "termination_date" TEXT,
    "tax_condition" "customer_tax_condition",
    "document_type" TEXT DEFAULT 'CUIT',
    "tax_id" TEXT,
    "fiscal_address" TEXT,
    "fiscal_city" TEXT,
    "fiscal_province" TEXT,
    "fiscal_zip_code" TEXT,

    CONSTRAINT "customers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "contacts" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "contact_name" TEXT,
    "constact_email" TEXT,
    "contact_phone" BIGINT,
    "contact_charge" TEXT,
    "company_id" UUID,
    "customer_id" UUID,
    "is_active" BOOLEAN DEFAULT true,
    "reason_for_termination" TEXT,
    "termination_date" TEXT,

    CONSTRAINT "contacts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "customer_services" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "service_name" TEXT,
    "company_id" UUID,
    "customer_id" UUID,
    "is_active" BOOLEAN DEFAULT true,
    "service_start" TEXT,
    "service_validity" TEXT,

    CONSTRAINT "customer_services_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "service_items" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "company_id" UUID NOT NULL,
    "customer_service_id" UUID NOT NULL,
    "item_name" TEXT NOT NULL,
    "item_description" TEXT NOT NULL,
    "item_price" DOUBLE PRECISION NOT NULL,
    "item_measure_units" INTEGER NOT NULL,
    "is_active" BOOLEAN DEFAULT true,

    CONSTRAINT "service_items_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "service_item_prices" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "service_item_id" UUID NOT NULL,
    "price" DECIMAL(12,2) NOT NULL,
    "period_month" INTEGER,
    "period_year" INTEGER,
    "is_enabled" BOOLEAN NOT NULL DEFAULT false,
    "notes" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "service_item_prices_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "measure_units" (
    "id" SERIAL NOT NULL,
    "unit" TEXT NOT NULL,
    "simbol" TEXT NOT NULL,
    "tipo" TEXT NOT NULL,

    CONSTRAINT "measure_units_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "assing_customer" (
    "id" SERIAL NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "customer_id" UUID NOT NULL,
    "employee_id" UUID NOT NULL,
    "equipment_id" UUID NOT NULL,

    CONSTRAINT "assing_customer_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "custom_form" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "company_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "form" JSONB NOT NULL,

    CONSTRAINT "custom_form_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "form_answers" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "form_id" UUID NOT NULL,
    "answer" JSONB NOT NULL,

    CONSTRAINT "form_answers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "modules" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "price" DOUBLE PRECISION NOT NULL,

    CONSTRAINT "modules_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "hired_modules" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "company_id" UUID,
    "module_id" UUID,
    "due_to" TEXT,

    CONSTRAINT "hired_modules_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "guild" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT,
    "company_id" UUID,
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "guild_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "covenant" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT,
    "company_id" UUID NOT NULL,
    "guild_id" UUID NOT NULL,
    "is_active" BOOLEAN DEFAULT true,

    CONSTRAINT "covenant_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "category" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT,
    "covenant_id" UUID,
    "is_active" BOOLEAN DEFAULT true,

    CONSTRAINT "category_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "category_employee" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "category_id" UUID,
    "emplyee_id" UUID,

    CONSTRAINT "category_employee_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "diagram_type" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT,
    "color" TEXT NOT NULL,
    "short_description" TEXT NOT NULL,
    "company_id" UUID NOT NULL,
    "work_active" BOOLEAN DEFAULT true,

    CONSTRAINT "diagram_type_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "employees_diagram" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "employee_id" UUID NOT NULL,
    "diagram_type" UUID NOT NULL,
    "day" INTEGER NOT NULL,
    "month" INTEGER NOT NULL,
    "year" INTEGER NOT NULL,

    CONSTRAINT "employees_diagram_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "diagrams_logs" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "employee_id" UUID NOT NULL,
    "diagram_id" UUID NOT NULL,
    "state" TEXT NOT NULL,
    "prev_state" TEXT NOT NULL,
    "prev_date" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "modified_by" UUID,

    CONSTRAINT "diagrams_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "dailyreport" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "company_id" UUID NOT NULL,
    "date" TEXT NOT NULL,
    "status" BOOLEAN,
    "is_active" BOOLEAN DEFAULT true,
    "creation_date" TEXT,
    "updated_at" TIMESTAMPTZ,

    CONSTRAINT "dailyreport_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "dailyreportrows" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "daily_report_id" UUID,
    "customer_id" UUID,
    "service_id" UUID,
    "item_id" UUID,
    "description" TEXT,
    "start_time" TEXT,
    "end_time" TEXT,
    "working_day" TEXT,
    "status" "daily_report_status" NOT NULL DEFAULT 'pendiente',
    "document_path" TEXT,
    "updated_at" TIMESTAMPTZ,

    CONSTRAINT "dailyreportrows_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "dailyreportemployeerelations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "daily_report_row_id" UUID,
    "employee_id" UUID,

    CONSTRAINT "dailyreportemployeerelations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "dailyreportequipmentrelations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "daily_report_row_id" UUID,
    "equipment_id" UUID,

    CONSTRAINT "dailyreportequipmentrelations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "types_of_repairs" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "company_id" UUID,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "multi_equipment" BOOLEAN NOT NULL DEFAULT false,
    "qr_close" BOOLEAN NOT NULL DEFAULT false,
    "criticity" TEXT,
    "type_of_maintenance" "type_of_maintenance_ENUM",

    CONSTRAINT "types_of_repairs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "repair_solicitudes" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "equipment_id" UUID NOT NULL,
    "reparation_type" UUID NOT NULL,
    "state" "repair_state" NOT NULL,
    "user_description" TEXT,
    "mechanic_description" TEXT,
    "user_id" UUID,
    "mechanic_id" UUID,
    "employee_id" UUID,
    "user_images" TEXT[],
    "mechanic_images" TEXT[],
    "end_date" TEXT,
    "kilometer" TEXT,
    "scheduled" TEXT,

    CONSTRAINT "repair_solicitudes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "repairlogs" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "repair_id" UUID,
    "title" TEXT,
    "description" TEXT,
    "modified_by_user" UUID,
    "modified_by_employee" UUID,
    "kilometer" TEXT,

    CONSTRAINT "repairlogs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "debug_logs" (
    "id" SERIAL NOT NULL,
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "message" TEXT,
    "data" JSONB,

    CONSTRAINT "debug_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "handle_errors" (
    "id" SERIAL NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "menssage" TEXT NOT NULL,
    "path" TEXT NOT NULL,

    CONSTRAINT "handle_errors_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "sent_emails" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "recipient" TEXT,
    "subject" TEXT NOT NULL,
    "content" TEXT,
    "status" TEXT NOT NULL,
    "sent_at" TIMESTAMPTZ,
    "error_message" TEXT,
    "template_name" TEXT,
    "metadata" JSONB,

    CONSTRAINT "sent_emails_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "storage_migrations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "document_id" TEXT NOT NULL,
    "old_path" TEXT NOT NULL,
    "new_path" TEXT NOT NULL,
    "status" TEXT,
    "error_message" TEXT,
    "executed_at" TIMESTAMPTZ,

    CONSTRAINT "storage_migrations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "trainings" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "company_id" UUID NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "passing_score" INTEGER NOT NULL DEFAULT 0,
    "test_limit_time" INTEGER NOT NULL DEFAULT 0,
    "status" "training_status" DEFAULT 'Borrador',
    "updated_at" TIMESTAMPTZ,
    "dictated_at" DATE,
    "deadline_at" DATE,
    "closed_at" TIMESTAMPTZ,
    "closed_by" UUID,
    "record_pdf_path" TEXT,
    "location" TEXT DEFAULT 'Capacitación Online',
    "instructor_id" UUID,
    "estimated_duration_minutes" INTEGER,
    "topics" "training_topic"[],
    "teaching_resources" TEXT,
    "material_delivered" BOOLEAN,
    "material_delivered_detail" TEXT,
    "evaluation_methods" "training_evaluation_method"[],
    "effectiveness_method" TEXT,
    "requires_new_actions" BOOLEAN,
    "new_actions_detail" TEXT,
    "validity_months" INTEGER,
    "version_number" INTEGER NOT NULL DEFAULT 1,
    "root_training_id" UUID,
    "previous_version_id" UUID,
    "superseded_at" TIMESTAMPTZ,
    "published_at" TIMESTAMPTZ,

    CONSTRAINT "trainings_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "training_instructors" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "full_name" TEXT NOT NULL,
    "position" TEXT,
    "license_numbers" TEXT,
    "signature_path" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "training_instructors_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "training_materials" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "training_id" UUID,
    "name" TEXT NOT NULL,
    "type" TEXT NOT NULL,
    "file_url" TEXT NOT NULL,
    "file_size" BIGINT,
    "order_index" INTEGER NOT NULL DEFAULT 0,
    "is_required" BOOLEAN DEFAULT true,

    CONSTRAINT "training_materials_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "training_questions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "training_id" UUID,
    "question_text" TEXT NOT NULL,
    "question_type" TEXT,
    "points" INTEGER,
    "order_index" INTEGER NOT NULL DEFAULT 0,
    "is_active" BOOLEAN DEFAULT true,

    CONSTRAINT "training_questions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "training_question_options" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "question_id" UUID,
    "option_text" TEXT NOT NULL,
    "is_correct" BOOLEAN DEFAULT false,
    "order_index" INTEGER NOT NULL DEFAULT 0,
    "is_active" BOOLEAN DEFAULT true,

    CONSTRAINT "training_question_options_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "training_assignments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "employee_id" UUID NOT NULL,
    "training_id" UUID,
    "assigned_by" UUID,
    "assigned_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "due_date" TIMESTAMPTZ,
    "is_mandatory" BOOLEAN DEFAULT false,

    CONSTRAINT "training_assignments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "training_attempts" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "employee_id" UUID NOT NULL,
    "training_id" UUID,
    "attempt_number" INTEGER NOT NULL DEFAULT 1,
    "started_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "completed_at" TIMESTAMPTZ,
    "score" INTEGER,
    "max_score" INTEGER NOT NULL,
    "passed" BOOLEAN,
    "time_spent_seconds" INTEGER,
    "signature_path" TEXT,
    "signed_at" TIMESTAMPTZ,
    "signature_ip" TEXT,
    "signature_user_agent" TEXT,
    "signer_full_name" TEXT,
    "signer_position" TEXT,

    CONSTRAINT "training_attempts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "training_attempt_answers" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "attempt_id" UUID,
    "question_id" UUID,
    "selected_option_id" UUID,
    "text_answer" TEXT,
    "is_correct" BOOLEAN,
    "answered_at" TIMESTAMPTZ,

    CONSTRAINT "training_attempt_answers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "training_tags" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT NOT NULL,
    "color" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "training_tags_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "training_tag_assignments" (
    "training_id" UUID NOT NULL,
    "tag_id" UUID NOT NULL,

    CONSTRAINT "training_tag_assignments_pkey" PRIMARY KEY ("training_id","tag_id")
);

-- CreateTable
CREATE TABLE "training_material_readings" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "employee_id" UUID NOT NULL,
    "material_id" UUID NOT NULL,
    "training_id" UUID,
    "read_at" TIMESTAMPTZ,

    CONSTRAINT "training_material_readings_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "employee_material_progress" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "employee_id" UUID NOT NULL,
    "material_id" UUID,
    "started_at" TIMESTAMPTZ,
    "completed_at" TIMESTAMPTZ,
    "time_spent_seconds" INTEGER,

    CONSTRAINT "employee_material_progress_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "hse_doc_types" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT,
    "short_description" TEXT,
    "company_id" UUID,
    "is_active" BOOLEAN DEFAULT true,

    CONSTRAINT "hse_doc_types_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "hse_documents" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "company_id" UUID,
    "created_by" UUID NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "file_name" TEXT NOT NULL,
    "file_path" TEXT NOT NULL,
    "file_size" BIGINT NOT NULL,
    "file_type" TEXT NOT NULL,
    "version" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "upload_date" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiry_date" TEXT,
    "docs_types" UUID,

    CONSTRAINT "hse_documents_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "hse_document_assignments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "document_id" UUID NOT NULL,
    "assignee_id" UUID,
    "assignee_type" TEXT NOT NULL,
    "assigned_by" UUID NOT NULL,
    "assigned_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "status" "hse_doc_status" NOT NULL,
    "accepted_at" TIMESTAMPTZ,
    "declined_at" TIMESTAMPTZ,
    "declined_reason" TEXT,

    CONSTRAINT "hse_document_assignments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "hse_document_assignment_versions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "assignment_id" UUID NOT NULL,
    "document_version_id" UUID NOT NULL,
    "assignee_id" UUID NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'pendiente',
    "accepted_at" TIMESTAMPTZ,
    "declined_at" TIMESTAMPTZ,
    "declined_reason" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "hse_document_assignment_versions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "hse_document_versions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "document_id" UUID NOT NULL,
    "created_by" UUID NOT NULL,
    "version" TEXT NOT NULL,
    "title" TEXT,
    "description" TEXT,
    "file_name" TEXT NOT NULL,
    "file_path" TEXT NOT NULL,
    "file_size" BIGINT,
    "file_type" TEXT,
    "status" TEXT,
    "change_log" TEXT,
    "expiry_date" TEXT,

    CONSTRAINT "hse_document_versions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "hse_document_tag_assignments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "document_id" UUID NOT NULL,
    "tag_id" UUID NOT NULL,

    CONSTRAINT "hse_document_tag_assignments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "hse_document_tags" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "name" TEXT NOT NULL,
    "color" TEXT,
    "company_id" UUID,
    "is_active" BOOLEAN DEFAULT true,
    "updated_at" TIMESTAMPTZ,

    CONSTRAINT "hse_document_tags_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "hse_document_type_assignmente" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "created_at" TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    "document_id" UUID NOT NULL,
    "docType_id" UUID NOT NULL,

    CONSTRAINT "hse_document_type_assignmente_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "accounts" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "type" TEXT NOT NULL,
    "provider" TEXT NOT NULL,
    "providerAccountId" TEXT NOT NULL,
    "refresh_token" TEXT,
    "access_token" TEXT,
    "expires_at" INTEGER,
    "token_type" TEXT,
    "scope" TEXT,
    "id_token" TEXT,
    "session_state" TEXT,

    CONSTRAINT "accounts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "auth_users" (
    "id" TEXT NOT NULL,
    "name" TEXT,
    "email" TEXT,
    "emailVerified" TIMESTAMP(3),
    "image" TEXT,

    CONSTRAINT "auth_users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "sessions" (
    "id" TEXT NOT NULL,
    "sessionToken" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "expires" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "verification_tokens" (
    "identifier" TEXT NOT NULL,
    "token" TEXT NOT NULL,
    "expires" TIMESTAMP(3) NOT NULL
);

-- CreateTable
CREATE TABLE "products" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "type" "product_type" NOT NULL DEFAULT 'PRODUCT',
    "unit_of_measure" TEXT NOT NULL DEFAULT 'UN',
    "cost_price" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "sale_price" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "vat_rate" DECIMAL(5,2) NOT NULL DEFAULT 21,
    "purchase_sale_type" "product_purchase_sale_type" NOT NULL DEFAULT 'PURCHASE_SALE',
    "profit_margin_percent" DECIMAL(7,2),
    "track_stock" BOOLEAN NOT NULL DEFAULT true,
    "min_stock" DECIMAL(12,3) DEFAULT 0,
    "max_stock" DECIMAL(12,3),
    "barcode" TEXT,
    "brand" TEXT,
    "status" "product_status" NOT NULL DEFAULT 'ACTIVE',
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "products_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "suppliers" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "business_name" TEXT NOT NULL,
    "trade_name" TEXT,
    "tax_id" TEXT NOT NULL,
    "tax_condition" "supplier_tax_condition" NOT NULL,
    "email" TEXT,
    "phone" TEXT,
    "website" TEXT,
    "address" TEXT,
    "city" TEXT,
    "province" TEXT,
    "zip_code" TEXT,
    "country" TEXT NOT NULL DEFAULT 'Argentina',
    "payment_term_days" INTEGER NOT NULL DEFAULT 0,
    "credit_limit" DECIMAL(12,2),
    "contact_name" TEXT,
    "contact_phone" TEXT,
    "contact_email" TEXT,
    "status" "supplier_status" NOT NULL DEFAULT 'ACTIVE',
    "notes" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "suppliers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "supplier_credit_applications" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "supplier_id" UUID NOT NULL,
    "invoice_id" UUID NOT NULL,
    "amount" DECIMAL(15,2) NOT NULL,
    "applied_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "applied_by" TEXT NOT NULL,
    "reversed_at" TIMESTAMPTZ,
    "reversed_by" TEXT,
    "notes" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "supplier_credit_applications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "credit_note_applications" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "supplier_id" UUID NOT NULL,
    "credit_note_id" UUID NOT NULL,
    "invoice_id" UUID,
    "payment_order_id" UUID,
    "amount" DECIMAL(15,2) NOT NULL,
    "applied_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "applied_by" TEXT NOT NULL,
    "reversed_at" TIMESTAMPTZ,
    "reversed_by" TEXT,
    "notes" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "credit_note_applications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "supplier_payment_methods" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "supplier_id" UUID NOT NULL,
    "company_id" UUID NOT NULL,
    "type" "payment_method" NOT NULL,
    "bank_name" TEXT,
    "account_holder" TEXT,
    "account_holder_tax_id" TEXT,
    "account_type" "supplier_account_type",
    "cbu" VARCHAR(22),
    "alias" TEXT,
    "currency" TEXT,
    "is_default" BOOLEAN NOT NULL DEFAULT false,
    "status" "supplier_status" NOT NULL DEFAULT 'ACTIVE',
    "check_bank_name" TEXT,
    "check_type" "supplier_check_type",
    "check_max_days" INTEGER,
    "check_payee" TEXT,
    "check_notes" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "created_by" UUID,
    "updated_by" UUID,

    CONSTRAINT "supplier_payment_methods_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "warehouses" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "type" "warehouse_type" NOT NULL DEFAULT 'MAIN',
    "address" TEXT,
    "city" TEXT,
    "province" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "warehouses_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "warehouse_stocks" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "warehouse_id" UUID NOT NULL,
    "product_id" UUID NOT NULL,
    "quantity" DECIMAL(12,3) NOT NULL DEFAULT 0,
    "reserved_qty" DECIMAL(12,3) NOT NULL DEFAULT 0,
    "available_qty" DECIMAL(12,3) NOT NULL DEFAULT 0,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "warehouse_stocks_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "stock_movements" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "warehouse_id" UUID NOT NULL,
    "product_id" UUID NOT NULL,
    "type" "stock_movement_type" NOT NULL,
    "quantity" DECIMAL(12,3) NOT NULL,
    "reference_type" TEXT,
    "reference_id" UUID,
    "notes" TEXT,
    "date" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "created_by" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "stock_movements_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "purchase_orders" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "supplier_id" UUID NOT NULL,
    "number" INTEGER NOT NULL,
    "full_number" TEXT NOT NULL,
    "issue_date" DATE NOT NULL,
    "expected_delivery_date" DATE,
    "payment_conditions" TEXT,
    "delivery_address" TEXT,
    "delivery_notes" TEXT,
    "currency" TEXT NOT NULL DEFAULT 'ARS',
    "exchange_rate" DECIMAL(15,4) NOT NULL DEFAULT 1,
    "subtotal" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "vat_amount" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "total" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "notes" TEXT,
    "status" "purchase_order_status" NOT NULL DEFAULT 'DRAFT',
    "invoicing_status" "purchase_order_invoicing_status" NOT NULL DEFAULT 'NOT_INVOICED',
    "approved_by" TEXT,
    "approved_at" TIMESTAMPTZ,
    "created_by" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "purchase_orders_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "purchase_order_attachments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "purchase_order_id" UUID NOT NULL,
    "file_name" TEXT NOT NULL,
    "file_key" TEXT NOT NULL,
    "file_size" INTEGER,
    "mime_type" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "purchase_order_attachments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "purchase_order_lines" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "order_id" UUID NOT NULL,
    "product_id" UUID,
    "description" TEXT NOT NULL,
    "quantity" DECIMAL(12,3) NOT NULL,
    "unit_cost" DECIMAL(12,3) NOT NULL,
    "vat_rate" DECIMAL(5,2) NOT NULL,
    "vat_amount" DECIMAL(12,3) NOT NULL,
    "subtotal" DECIMAL(12,3) NOT NULL,
    "total" DECIMAL(12,3) NOT NULL,
    "received_qty" DECIMAL(12,3) NOT NULL DEFAULT 0,
    "invoiced_qty" DECIMAL(12,3) NOT NULL DEFAULT 0,

    CONSTRAINT "purchase_order_lines_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "purchase_order_installments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "order_id" UUID NOT NULL,
    "number" INTEGER NOT NULL,
    "due_date" DATE NOT NULL,
    "amount" DECIMAL(12,2) NOT NULL,
    "status" "purchase_order_installment_status" NOT NULL DEFAULT 'PENDING',
    "purchase_invoice_id" UUID,
    "notes" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "purchase_order_installments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "purchase_invoices" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "supplier_id" UUID NOT NULL,
    "voucher_type" "voucher_type" NOT NULL,
    "point_of_sale" TEXT NOT NULL,
    "number" TEXT NOT NULL,
    "full_number" TEXT NOT NULL,
    "issue_date" TIMESTAMPTZ NOT NULL,
    "due_date" TIMESTAMPTZ,
    "cae" TEXT,
    "currency" TEXT NOT NULL DEFAULT 'ARS',
    "exchange_rate" DECIMAL(12,4) NOT NULL DEFAULT 1,
    "order_exchange_rate" DECIMAL(15,4),
    "subtotal" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "vat_amount" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "other_taxes" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "total" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "notes" TEXT,
    "status" "purchase_invoice_status" NOT NULL DEFAULT 'DRAFT',
    "receiving_status" "purchase_invoice_receiving_status" NOT NULL DEFAULT 'NOT_RECEIVED',
    "document_url" TEXT,
    "document_key" TEXT,
    "original_invoice_id" UUID,
    "purchase_order_id" UUID,
    "global_discount_type" "discount_type",
    "global_discount_value" DECIMAL(12,2),
    "discount_amount" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "other_charges" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "created_by" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "purchase_invoices_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "purchase_invoice_other_charges" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "invoice_id" UUID NOT NULL,
    "description" TEXT NOT NULL,
    "amount" DECIMAL(12,3) NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "purchase_invoice_other_charges_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "purchase_invoice_lines" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "invoice_id" UUID NOT NULL,
    "product_id" UUID,
    "description" TEXT NOT NULL,
    "quantity" DECIMAL(12,3) NOT NULL,
    "unit_cost" DECIMAL(12,3) NOT NULL,
    "vat_rate" DECIMAL(5,2) NOT NULL,
    "vat_amount" DECIMAL(12,3) NOT NULL,
    "subtotal" DECIMAL(12,3) NOT NULL,
    "total" DECIMAL(12,3) NOT NULL,
    "purchase_order_line_id" UUID,
    "received_qty" DECIMAL(12,3) NOT NULL DEFAULT 0,
    "discount_type" "discount_type",
    "discount_value" DECIMAL(12,3),
    "discount_amount" DECIMAL(12,3) NOT NULL DEFAULT 0,

    CONSTRAINT "purchase_invoice_lines_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "receiving_notes" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "supplier_id" UUID NOT NULL,
    "warehouse_id" UUID NOT NULL,
    "number" INTEGER NOT NULL,
    "full_number" TEXT NOT NULL,
    "purchase_order_id" UUID,
    "purchase_invoice_id" UUID,
    "reception_date" DATE NOT NULL,
    "notes" TEXT,
    "status" "receiving_note_status" NOT NULL DEFAULT 'DRAFT',
    "created_by" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "receiving_notes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "receiving_note_lines" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "receiving_note_id" UUID NOT NULL,
    "product_id" UUID NOT NULL,
    "description" TEXT NOT NULL,
    "quantity" DECIMAL(12,3) NOT NULL,
    "purchase_order_line_id" UUID,
    "purchase_invoice_line_id" UUID,
    "notes" TEXT,

    CONSTRAINT "receiving_note_lines_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "withdrawal_orders" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "warehouse_id" UUID NOT NULL,
    "number" INTEGER NOT NULL,
    "full_number" TEXT NOT NULL,
    "request_date" DATE NOT NULL,
    "notes" TEXT,
    "status" "withdrawal_order_status" NOT NULL DEFAULT 'DRAFT',
    "approved_by" TEXT,
    "approved_at" TIMESTAMPTZ,
    "completed_at" TIMESTAMPTZ,
    "employee_id" UUID,
    "vehicle_id" UUID,
    "created_by" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "withdrawal_orders_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "withdrawal_order_lines" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "order_id" UUID NOT NULL,
    "product_id" UUID NOT NULL,
    "description" TEXT NOT NULL,
    "quantity" DECIMAL(12,3) NOT NULL,
    "notes" TEXT,

    CONSTRAINT "withdrawal_order_lines_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash_registers" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "location" TEXT,
    "status" "cash_register_status" NOT NULL DEFAULT 'ACTIVE',
    "is_default" BOOLEAN NOT NULL DEFAULT false,
    "created_by" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "cash_registers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash_register_sessions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "cash_register_id" UUID NOT NULL,
    "company_id" UUID NOT NULL,
    "session_number" INTEGER NOT NULL,
    "status" "session_status" NOT NULL DEFAULT 'OPEN',
    "opening_balance" DECIMAL(15,2) NOT NULL DEFAULT 0,
    "expected_balance" DECIMAL(15,2) NOT NULL DEFAULT 0,
    "actual_balance" DECIMAL(15,2),
    "difference" DECIMAL(15,2),
    "opening_notes" TEXT,
    "closing_notes" TEXT,
    "opened_by" TEXT NOT NULL,
    "closed_by" TEXT,
    "opened_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "closed_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "cash_register_sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash_movements" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "session_id" UUID NOT NULL,
    "cash_register_id" UUID NOT NULL,
    "company_id" UUID NOT NULL,
    "type" "cash_movement_type" NOT NULL,
    "amount" DECIMAL(15,2) NOT NULL,
    "date" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "description" TEXT NOT NULL,
    "reference" TEXT,
    "purchase_invoice_id" UUID,
    "payment_order_id" UUID,
    "created_by" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "cash_movements_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bank_accounts" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "bank_name" TEXT NOT NULL,
    "account_number" TEXT NOT NULL,
    "account_type" "bank_account_type" NOT NULL,
    "cbu" TEXT,
    "alias" TEXT,
    "currency" TEXT NOT NULL DEFAULT 'ARS',
    "balance" DECIMAL(15,2) NOT NULL DEFAULT 0,
    "status" "bank_account_status" NOT NULL DEFAULT 'ACTIVE',
    "created_by" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "bank_accounts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bank_movements" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "bank_account_id" UUID NOT NULL,
    "company_id" UUID NOT NULL,
    "type" "bank_movement_type" NOT NULL,
    "amount" DECIMAL(15,2) NOT NULL,
    "date" TIMESTAMPTZ NOT NULL,
    "description" TEXT NOT NULL,
    "reference" TEXT,
    "statement_number" TEXT,
    "reference_type" TEXT,
    "reference_id" UUID,
    "payment_order_id" UUID,
    "reconciled" BOOLEAN NOT NULL DEFAULT false,
    "reconciled_at" TIMESTAMPTZ,
    "reconciled_by" TEXT,
    "created_by" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "bank_movements_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "payment_orders" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "supplier_id" UUID,
    "number" INTEGER NOT NULL,
    "full_number" TEXT NOT NULL,
    "date" TIMESTAMPTZ NOT NULL,
    "currency" TEXT NOT NULL DEFAULT 'ARS',
    "exchange_rate" DECIMAL(15,4) NOT NULL DEFAULT 1,
    "total_amount" DECIMAL(15,2) NOT NULL,
    "retentions_total" DECIMAL(15,2) NOT NULL DEFAULT 0,
    "credits_total" DECIMAL(15,2) NOT NULL DEFAULT 0,
    "net_to_pay" DECIMAL(15,2),
    "notes" TEXT,
    "status" "payment_order_status" NOT NULL DEFAULT 'DRAFT',
    "document_url" TEXT,
    "document_key" TEXT,
    "created_by" TEXT NOT NULL,
    "confirmed_by" TEXT,
    "confirmed_at" TIMESTAMPTZ,
    "paid_by" TEXT,
    "paid_at" TIMESTAMPTZ,
    "scheduled_payment_date" DATE,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "payment_orders_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tax_types" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "kind" "tax_kind" NOT NULL,
    "scope" "tax_scope" NOT NULL DEFAULT 'NATIONAL',
    "jurisdiction" TEXT,
    "calculation_base" "tax_calculation_base" NOT NULL DEFAULT 'NET',
    "default_rate" DECIMAL(8,4) NOT NULL DEFAULT 0,
    "min_taxable_amount" DECIMAL(15,2),
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "notes" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "tax_types_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "purchase_invoice_perceptions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "invoice_id" UUID NOT NULL,
    "tax_type_id" UUID NOT NULL,
    "base_amount" DECIMAL(15,3) NOT NULL,
    "rate" DECIMAL(8,4) NOT NULL,
    "amount" DECIMAL(15,3) NOT NULL,
    "notes" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "purchase_invoice_perceptions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "payment_order_retentions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "payment_order_id" UUID NOT NULL,
    "tax_type_id" UUID NOT NULL,
    "base_amount" DECIMAL(15,2) NOT NULL,
    "rate" DECIMAL(8,4) NOT NULL,
    "amount" DECIMAL(15,2) NOT NULL,
    "certificate_number" TEXT,
    "certificate_url" TEXT,
    "notes" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "payment_order_retentions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "retention_certificate_sequences" (
    "company_id" UUID NOT NULL,
    "tax_type_id" UUID NOT NULL,
    "last_number" INTEGER NOT NULL DEFAULT 0,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "retention_certificate_sequences_pkey" PRIMARY KEY ("company_id","tax_type_id")
);

-- CreateTable
CREATE TABLE "payment_order_items" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "payment_order_id" UUID NOT NULL,
    "invoice_id" UUID,
    "expense_id" UUID,
    "amount" DECIMAL(15,2) NOT NULL,
    "currency" TEXT NOT NULL DEFAULT 'ARS',
    "exchange_rate" DECIMAL(15,4) NOT NULL DEFAULT 1,
    "amount_in_order_currency" DECIMAL(15,2) NOT NULL,
    "discount_pct" DECIMAL(5,2) NOT NULL DEFAULT 0,
    "discount_amount" DECIMAL(15,2) NOT NULL DEFAULT 0,
    "is_on_account" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "payment_order_items_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "payment_order_payments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "payment_order_id" UUID NOT NULL,
    "payment_method" "payment_method" NOT NULL,
    "amount" DECIMAL(15,2) NOT NULL,
    "cash_register_id" UUID,
    "bank_account_id" UUID,
    "supplier_payment_method_id" UUID,
    "check_number" TEXT,
    "card_last4" TEXT,
    "reference" TEXT,
    "check_id" UUID,

    CONSTRAINT "payment_order_payments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "checks" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "type" "check_type" NOT NULL,
    "status" "check_status" NOT NULL DEFAULT 'PORTFOLIO',
    "check_number" TEXT NOT NULL,
    "bank_name" TEXT NOT NULL,
    "branch" TEXT,
    "account_number" TEXT,
    "amount" DECIMAL(15,2) NOT NULL,
    "issue_date" TIMESTAMPTZ NOT NULL,
    "due_date" TIMESTAMPTZ NOT NULL,
    "drawer_name" TEXT NOT NULL,
    "drawer_tax_id" TEXT,
    "payee_name" TEXT,
    "customer_id" UUID,
    "supplier_id" UUID,
    "payment_order_payment_id" UUID,
    "bank_account_id" UUID,
    "bank_movement_id" UUID,
    "endorsed_to_name" TEXT,
    "endorsed_to_tax_id" TEXT,
    "endorsed_at" TIMESTAMPTZ,
    "rejected_at" TIMESTAMPTZ,
    "rejection_reason" TEXT,
    "deposited_at" TIMESTAMPTZ,
    "cleared_at" TIMESTAMPTZ,
    "notes" TEXT,
    "created_by" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "checks_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "expense_categories" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "expense_categories_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "expenses" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "number" INTEGER NOT NULL,
    "full_number" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "amount" DECIMAL(15,2) NOT NULL,
    "date" DATE NOT NULL,
    "due_date" DATE,
    "status" "expense_status" NOT NULL DEFAULT 'DRAFT',
    "notes" TEXT,
    "category_id" UUID NOT NULL,
    "supplier_id" UUID,
    "purchase_order_id" UUID,
    "created_by" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "expenses_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "expense_attachments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "expense_id" UUID NOT NULL,
    "file_name" TEXT NOT NULL,
    "file_key" TEXT NOT NULL,
    "file_size" INTEGER,
    "mime_type" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "expense_attachments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "config_cct" (
    "id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "company_id" UUID NOT NULL,
    "cct_codigo" TEXT NOT NULL,
    "cct_nombre" TEXT NOT NULL,
    "vigencia_desde" VARCHAR(7) NOT NULL,
    "vigencia_hasta" VARCHAR(7),
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "descripcion" TEXT,

    CONSTRAINT "config_cct_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "categoria_cct" (
    "id" UUID NOT NULL,
    "config_cct_id" UUID NOT NULL,
    "codigo" TEXT NOT NULL,
    "nombre" TEXT NOT NULL,
    "orden" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "categoria_cct_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "concepto_cct" (
    "id" UUID NOT NULL,
    "config_cct_id" UUID NOT NULL,
    "codigo" TEXT NOT NULL,
    "nombre" TEXT NOT NULL,
    "tipo" "tipo_concepto_cct" NOT NULL,
    "aplica_en" "ambito_concepto_cct"[],
    "clase_calculo" "clase_calculo_concepto" NOT NULL,
    "parametros" JSONB NOT NULL,
    "orden" INTEGER NOT NULL DEFAULT 0,
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "concepto_cct_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valor_concepto_categoria" (
    "id" UUID NOT NULL,
    "concepto_cct_id" UUID NOT NULL,
    "categoria_cct_id" UUID NOT NULL,
    "valor" DECIMAL(15,2) NOT NULL,

    CONSTRAINT "valor_concepto_categoria_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tope_imponible" (
    "id" UUID NOT NULL,
    "codigo" TEXT NOT NULL,
    "vigencia_desde" VARCHAR(7) NOT NULL,
    "valor" DECIMAL(15,2) NOT NULL,
    "fuente" TEXT,

    CONSTRAINT "tope_imponible_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "costo_equipo" (
    "id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "vehicle_id" UUID NOT NULL,
    "company_id" UUID NOT NULL,
    "valor_compra" DECIMAL(15,2) NOT NULL,
    "moneda_compra" TEXT NOT NULL DEFAULT 'ARS',
    "valor_compra_usd" DECIMAL(15,2),
    "tipo_cambio_compra" DECIMAL(15,4),
    "valor_residual_pct" DECIMAL(5,4) NOT NULL,
    "anios_amortizacion" INTEGER NOT NULL,
    "km_anuales" INTEGER NOT NULL DEFAULT 0,
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "costo_equipo_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "exchange_rates" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "moneda_origen" TEXT NOT NULL DEFAULT 'USD',
    "moneda_destino" TEXT NOT NULL DEFAULT 'ARS',
    "valor" DECIMAL(15,4) NOT NULL,
    "fecha" DATE NOT NULL,
    "fuente" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "exchange_rates_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "indices" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "nombre" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "indices_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "index_values" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "indice_id" UUID NOT NULL,
    "mes" INTEGER NOT NULL,
    "anio" INTEGER NOT NULL,
    "variacion" DECIMAL(8,4) NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "index_values_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "costo_tipo_equipo" (
    "id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "company_id" UUID NOT NULL,
    "type_id" UUID NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "costo_tipo_equipo_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "concepto_equipo" (
    "id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "company_id" UUID NOT NULL,
    "codigo" TEXT NOT NULL,
    "nombre" TEXT NOT NULL,
    "clase" "clase_item_costo" NOT NULL,
    "clase_calculo" "clase_calculo_concepto_equipo" NOT NULL,
    "parametros" JSONB NOT NULL,
    "product_id" UUID,
    "indice_id" UUID,
    "precio_actualizado_at" TIMESTAMPTZ(6),
    "orden" INTEGER NOT NULL DEFAULT 0,
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "concepto_equipo_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "concepto_tipo_equipo" (
    "id" UUID NOT NULL,
    "costo_tipo_equipo_id" UUID NOT NULL,
    "concepto_equipo_id" UUID NOT NULL,
    "orden" INTEGER NOT NULL DEFAULT 0,
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "concepto_tipo_equipo_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "servicio_contrato" (
    "id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "company_id" UUID NOT NULL,
    "customer_id" UUID NOT NULL,
    "config_cct_id" UUID NOT NULL,
    "nombre" VARCHAR(160) NOT NULL,
    "descripcion" TEXT,
    "fecha_inicio" VARCHAR(10) NOT NULL,
    "fecha_fin" VARCHAR(10),
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "margen_iibb" DECIMAL(5,4) NOT NULL DEFAULT 0,
    "margen_debcred" DECIMAL(5,4) NOT NULL DEFAULT 0,
    "margen_estructura" DECIMAL(5,4) NOT NULL DEFAULT 0,
    "margen_ganancia" DECIMAL(5,4) NOT NULL DEFAULT 0,
    "licencia_ordenanza" DECIMAL(5,4) NOT NULL DEFAULT 0,
    "config_servicio" JSONB,

    CONSTRAINT "servicio_contrato_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "asignacion_mod" (
    "id" UUID NOT NULL,
    "servicio_id" UUID NOT NULL,
    "employee_id" UUID NOT NULL,
    "categoria_cct_id" UUID NOT NULL,
    "afectacion_pct" DECIMAL(5,4) NOT NULL,
    "antiguedad_anios" INTEGER NOT NULL DEFAULT 0,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "overrides_calculo" JSONB,

    CONSTRAINT "asignacion_mod_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "asignacion_equipo_servicio" (
    "id" UUID NOT NULL,
    "servicio_id" UUID NOT NULL,
    "vehicle_id" UUID NOT NULL,
    "afectacion_pct" DECIMAL(5,4) NOT NULL DEFAULT 1,
    "km_mensuales" INTEGER NOT NULL DEFAULT 0,
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "asignacion_equipo_servicio_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "item_ocp" (
    "id" UUID NOT NULL,
    "servicio_id" UUID NOT NULL,
    "grupo" VARCHAR(40) NOT NULL,
    "concepto" VARCHAR(160) NOT NULL,
    "costo_anual" DECIMAL(15,2) NOT NULL,
    "cantidad_personas" DECIMAL(5,2) NOT NULL DEFAULT 1,
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "item_ocp_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "registro_combustible" (
    "id" UUID NOT NULL,
    "servicio_id" UUID NOT NULL,
    "vehicle_id" UUID NOT NULL,
    "periodo" VARCHAR(7) NOT NULL,
    "litros_mensuales" DECIMAL(10,2) NOT NULL,
    "precio_gasoil_lt" DECIMAL(15,2) NOT NULL,
    "litros_urea" DECIMAL(10,2) NOT NULL DEFAULT 0,
    "precio_urea_lt" DECIMAL(15,2) NOT NULL DEFAULT 0,

    CONSTRAINT "registro_combustible_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "composicion_costo" (
    "id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "servicio_id" UUID NOT NULL,
    "periodo" VARCHAR(7) NOT NULL,
    "config_cct_id" UUID NOT NULL,
    "subtotal_mod" DECIMAL(15,2) NOT NULL,
    "subtotal_equipos" DECIMAL(15,2) NOT NULL,
    "subtotal_combustible" DECIMAL(15,2) NOT NULL,
    "subtotal_ocp" DECIMAL(15,2) NOT NULL,
    "total_costo_directo" DECIMAL(15,2) NOT NULL,
    "total_con_margenes" DECIMAL(15,2) NOT NULL,
    "precio_mensual" DECIMAL(15,2) NOT NULL,
    "detalle_json" JSONB NOT NULL,
    "pdf_path" VARCHAR(500),

    CONSTRAINT "composicion_costo_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "output_composicion" (
    "id" UUID NOT NULL,
    "composicion_id" UUID NOT NULL,
    "tipo_output_id" UUID NOT NULL,
    "valor" DECIMAL(15,4) NOT NULL,
    "detalle_calculo" JSONB,

    CONSTRAINT "output_composicion_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tipo_output_servicio" (
    "id" UUID NOT NULL,
    "servicio_id" UUID NOT NULL,
    "codigo" VARCHAR(40) NOT NULL,
    "nombre" VARCHAR(120) NOT NULL,
    "formula" JSONB NOT NULL,
    "orden" INTEGER NOT NULL DEFAULT 0,
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "tipo_output_servicio_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "formula_polinomica" (
    "id" UUID NOT NULL,
    "servicio_id" UUID NOT NULL,
    "descripcion" TEXT,
    "fecha_base" VARCHAR(7) NOT NULL,
    "precio_base" DECIMAL(15,2) NOT NULL,

    CONSTRAINT "formula_polinomica_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "componente_formula" (
    "id" UUID NOT NULL,
    "formula_id" UUID NOT NULL,
    "codigo" VARCHAR(20) NOT NULL,
    "nombre" VARCHAR(120) NOT NULL,
    "tipo_indice" "tipo_indice_polinomico" NOT NULL,
    "ponderacion" DECIMAL(5,4) NOT NULL,
    "valor_indice_base" DECIMAL(15,4) NOT NULL,
    "fuente_indice" VARCHAR(160),

    CONSTRAINT "componente_formula_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "periodo_formula_polinomica" (
    "id" UUID NOT NULL,
    "formula_id" UUID NOT NULL,
    "servicio_id" UUID NOT NULL,
    "periodo" VARCHAR(7) NOT NULL,
    "ajuste_porcentual_acumulado" DECIMAL(10,6) NOT NULL,
    "ajuste_monto" DECIMAL(15,2) NOT NULL,
    "valor_ajustado" DECIMAL(15,2) NOT NULL,
    "importe_certificado" DECIMAL(15,2),
    "retroactivo_acumulado" DECIMAL(15,2),

    CONSTRAINT "periodo_formula_polinomica_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "valor_componente_periodo" (
    "id" UUID NOT NULL,
    "periodo_id" UUID NOT NULL,
    "componente_id" UUID NOT NULL,
    "valor_indice" DECIMAL(15,4) NOT NULL,
    "variacion_pct" DECIMAL(10,6) NOT NULL,
    "contribucion_pct" DECIMAL(10,6) NOT NULL,

    CONSTRAINT "valor_componente_periodo_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "liquidacion_sueldo" (
    "id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "company_id" UUID NOT NULL,
    "employee_id" UUID NOT NULL,
    "config_cct_id" UUID NOT NULL,
    "categoria_cct_id" UUID NOT NULL,
    "periodo" VARCHAR(7) NOT NULL,
    "estado" "estado_liquidacion" NOT NULL DEFAULT 'borrador',
    "dias_trabajados" INTEGER NOT NULL DEFAULT 30,
    "inasistencias_dias" INTEGER NOT NULL DEFAULT 0,
    "hs_nocturnas" DECIMAL(8,2) NOT NULL DEFAULT 0,
    "hs_extras_50" DECIMAL(8,2) NOT NULL DEFAULT 0,
    "hs_extras_100" DECIMAL(8,2) NOT NULL DEFAULT 0,
    "dias_feriado" INTEGER NOT NULL DEFAULT 0,
    "dias_desarraigo" INTEGER NOT NULL DEFAULT 0,
    "inputs_extra" JSONB,
    "total_remunerativo" DECIMAL(15,2) NOT NULL,
    "total_no_remun" DECIMAL(15,2) NOT NULL,
    "total_descuentos" DECIMAL(15,2) NOT NULL,
    "total_sac" DECIMAL(15,2) NOT NULL DEFAULT 0,
    "neto_a_pagar" DECIMAL(15,2) NOT NULL,
    "conceptos_json" JSONB NOT NULL,
    "pdf_path" TEXT,

    CONSTRAINT "liquidacion_sueldo_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "support_ticket_views" (
    "user_id" UUID NOT NULL,
    "taskapp_ticket_id" BIGINT NOT NULL,
    "last_seen_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "last_seen_status_id" BIGINT NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "support_ticket_views_pkey" PRIMARY KEY ("user_id","taskapp_ticket_id")
);

-- CreateTable
CREATE TABLE "ai_provider_config" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "provider" TEXT NOT NULL,
    "api_key" TEXT,
    "model" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ai_provider_config_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "sales_points_of_sale" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "number" INTEGER NOT NULL,
    "name" TEXT NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "sales_points_of_sale_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "sales_number_sequences" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "point_of_sale_id" UUID NOT NULL,
    "voucher_type" "voucher_type" NOT NULL,
    "next_number" INTEGER NOT NULL DEFAULT 1,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "sales_number_sequences_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "sales_invoices" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "customer_id" UUID NOT NULL,
    "point_of_sale_id" UUID,
    "voucher_type" "voucher_type" NOT NULL,
    "number" INTEGER,
    "full_number" TEXT,
    "issue_date" TIMESTAMPTZ NOT NULL,
    "due_date" TIMESTAMPTZ,
    "cae" TEXT,
    "cae_expiry_date" TIMESTAMPTZ,
    "currency" TEXT NOT NULL DEFAULT 'ARS',
    "exchange_rate" DECIMAL(12,4) NOT NULL DEFAULT 1,
    "subtotal" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "vat_amount" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "other_taxes" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "other_charges" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "discount_amount" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "total" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "global_discount_type" "discount_type",
    "global_discount_value" DECIMAL(12,2),
    "notes" TEXT,
    "status" "sales_invoice_status" NOT NULL DEFAULT 'DRAFT',
    "document_url" TEXT,
    "document_key" TEXT,
    "original_invoice_id" UUID,
    "created_by" TEXT,
    "confirmed_by" TEXT,
    "confirmed_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "sales_invoices_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "sales_invoice_lines" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "invoice_id" UUID NOT NULL,
    "product_id" UUID,
    "service_item_id" UUID,
    "description" TEXT NOT NULL,
    "quantity" DECIMAL(12,3) NOT NULL,
    "unit_price" DECIMAL(12,3) NOT NULL,
    "vat_rate" DECIMAL(5,2) NOT NULL,
    "vat_amount" DECIMAL(12,3) NOT NULL,
    "subtotal" DECIMAL(12,3) NOT NULL,
    "total" DECIMAL(12,3) NOT NULL,
    "discount_type" "discount_type",
    "discount_value" DECIMAL(12,3),
    "discount_amount" DECIMAL(12,3) NOT NULL DEFAULT 0,

    CONSTRAINT "sales_invoice_lines_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "sales_invoice_perceptions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "invoice_id" UUID NOT NULL,
    "tax_type_id" UUID NOT NULL,
    "base_amount" DECIMAL(15,3) NOT NULL,
    "rate" DECIMAL(8,4) NOT NULL,
    "amount" DECIMAL(15,3) NOT NULL,
    "notes" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "sales_invoice_perceptions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "sales_invoice_other_charges" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "invoice_id" UUID NOT NULL,
    "description" TEXT NOT NULL,
    "amount" DECIMAL(12,3) NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "sales_invoice_other_charges_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "receipts" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "customer_id" UUID NOT NULL,
    "number" INTEGER NOT NULL,
    "full_number" TEXT NOT NULL,
    "date" TIMESTAMPTZ NOT NULL,
    "total_amount" DECIMAL(15,2) NOT NULL DEFAULT 0,
    "notes" TEXT,
    "status" "receipt_status" NOT NULL DEFAULT 'DRAFT',
    "document_url" TEXT,
    "document_key" TEXT,
    "created_by" TEXT,
    "confirmed_by" TEXT,
    "confirmed_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "receipts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "receipt_items" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "receipt_id" UUID NOT NULL,
    "invoice_id" UUID NOT NULL,
    "amount" DECIMAL(15,2) NOT NULL,

    CONSTRAINT "receipt_items_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "receipt_payments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "receipt_id" UUID NOT NULL,
    "payment_method" "sales_payment_method" NOT NULL,
    "amount" DECIMAL(15,2) NOT NULL,
    "reference" TEXT,
    "check_number" TEXT,
    "check_bank" TEXT,
    "check_due_date" TIMESTAMPTZ,
    "notes" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "receipt_payments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "receipt_withholdings" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "receipt_id" UUID NOT NULL,
    "tax_type" "withholding_tax_type" NOT NULL,
    "rate" DECIMAL(8,4),
    "amount" DECIMAL(15,2) NOT NULL,
    "certificate_number" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "receipt_withholdings_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "torque_specs" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "brand_id" BIGINT NOT NULL,
    "configuration" TEXT NOT NULL,
    "nm_min" INTEGER NOT NULL,
    "nm_max" INTEGER NOT NULL,
    "ftlb_min" INTEGER,
    "ftlb_max" INTEGER,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "torque_specs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "torque_certificates" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "company_id" UUID NOT NULL,
    "number" INTEGER NOT NULL,
    "full_number" TEXT NOT NULL,
    "vehicle_id" UUID NOT NULL,
    "sheet_format" "torque_sheet_format" NOT NULL,
    "nut_count" INTEGER,
    "date" DATE NOT NULL,
    "driver_name" TEXT NOT NULL,
    "mechanic_name" TEXT NOT NULL,
    "place" TEXT NOT NULL,
    "tool_type" TEXT NOT NULL,
    "calibration_di" TEXT,
    "calibration_dd" TEXT,
    "calibration_td" TEXT,
    "calibration_ti" TEXT,
    "required_torque" TEXT NOT NULL,
    "meets_requirement" BOOLEAN NOT NULL,
    "tolerance_range_nm" TEXT,
    "bolt_condition" "torque_bolt_condition" NOT NULL,
    "vehicle_domain" TEXT,
    "vehicle_intern_number" TEXT,
    "vehicle_brand_name" TEXT,
    "created_by" UUID,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "torque_certificates_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "torque_certificate_checks" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "certificate_id" UUID NOT NULL,
    "item_key" TEXT NOT NULL,
    "value" BOOLEAN NOT NULL,
    "observations" TEXT,

    CONSTRAINT "torque_certificate_checks_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_table_preferences" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "table_id" TEXT NOT NULL,
    "column_visibility" JSONB DEFAULT '{}',
    "filter_visibility" JSONB DEFAULT '{}',
    "created_at" TIMESTAMPTZ(6) DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "user_table_preferences_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "provinces_id_key" ON "provinces"("id");

-- CreateIndex
CREATE INDEX "cities_province_id_idx" ON "cities"("province_id");

-- CreateIndex
CREATE INDEX "roles_company_id_idx" ON "roles"("company_id");

-- CreateIndex
CREATE UNIQUE INDEX "roles_name_company_id_key" ON "roles"("name", "company_id");

-- CreateIndex
CREATE UNIQUE INDEX "permissions_code_key" ON "permissions"("code");

-- CreateIndex
CREATE INDEX "permissions_module_idx" ON "permissions"("module");

-- CreateIndex
CREATE INDEX "role_permissions_permission_id_idx" ON "role_permissions"("permission_id");

-- CreateIndex
CREATE INDEX "user_roles_company_id_idx" ON "user_roles"("company_id");

-- CreateIndex
CREATE INDEX "user_roles_role_id_idx" ON "user_roles"("role_id");

-- CreateIndex
CREATE UNIQUE INDEX "profile_credentialId_key" ON "profile"("credential_id");

-- CreateIndex
CREATE UNIQUE INDEX "profile_email_key" ON "profile"("email");

-- CreateIndex
CREATE UNIQUE INDEX "auth_tokens_token_hash_key" ON "auth_tokens"("token_hash");

-- CreateIndex
CREATE INDEX "auth_tokens_profile_id_type_idx" ON "auth_tokens"("profile_id", "type");

-- CreateIndex
CREATE UNIQUE INDEX "company_compay_cuit_key" ON "company"("company_cuit");

-- CreateIndex
CREATE UNIQUE INDEX "pdf_settings_company_id_key" ON "pdf_settings"("company_id");

-- CreateIndex
CREATE INDEX "pdf_email_settings_company_id_idx" ON "pdf_email_settings"("company_id");

-- CreateIndex
CREATE UNIQUE INDEX "industry_type_type_key" ON "industry_type"("name");

-- CreateIndex
CREATE UNIQUE INDEX "companies_employees_cuil_key" ON "employees"("cuil");

-- CreateIndex
CREATE UNIQUE INDEX "companies_employees_document_number_key" ON "employees"("document_number");

-- CreateIndex
CREATE INDEX "employees_company_id_idx" ON "employees"("company_id");

-- CreateIndex
CREATE INDEX "employees_company_id_is_active_idx" ON "employees"("company_id", "is_active");

-- CreateIndex
CREATE INDEX "companies_employees_company_id_idx" ON "companies_employees"("company_id");

-- CreateIndex
CREATE INDEX "companies_employees_employee_id_idx" ON "companies_employees"("employee_id");

-- CreateIndex
CREATE UNIQUE INDEX "brand_vehicles_name_key" ON "brand_vehicles"("name");

-- CreateIndex
CREATE UNIQUE INDEX "vehicles_domain_key" ON "vehicles"("domain");

-- CreateIndex
CREATE INDEX "types_of_contracts_company_id_idx" ON "types_of_contracts"("company_id");

-- CreateIndex
CREATE UNIQUE INDEX "document_types_name_key" ON "document_types"("name");

-- CreateIndex
CREATE UNIQUE INDEX "documents_employees_docoment_path_key" ON "documents_employees"("document_path");

-- CreateIndex
CREATE INDEX "documents_employees_applies_idx" ON "documents_employees"("applies");

-- CreateIndex
CREATE INDEX "documents_employees_id_document_types_idx" ON "documents_employees"("id_document_types");

-- CreateIndex
CREATE INDEX "documents_employees_state_idx" ON "documents_employees"("state");

-- CreateIndex
CREATE INDEX "documents_employees_created_at_idx" ON "documents_employees"("created_at");

-- CreateIndex
CREATE UNIQUE INDEX "documents_equipment_document_path_key" ON "documents_equipment"("document_path");

-- CreateIndex
CREATE INDEX "vtv_appointments_company_id_idx" ON "vtv_appointments"("company_id");

-- CreateIndex
CREATE INDEX "vtv_appointments_vehicle_id_idx" ON "vtv_appointments"("vehicle_id");

-- CreateIndex
CREATE INDEX "vtv_appointments_document_equipment_id_idx" ON "vtv_appointments"("document_equipment_id");

-- CreateIndex
CREATE INDEX "vtv_appointments_status_idx" ON "vtv_appointments"("status");

-- CreateIndex
CREATE INDEX "vtv_appointments_appointment_date_idx" ON "vtv_appointments"("appointment_date");

-- CreateIndex
CREATE INDEX "alert_acknowledgements_company_id_idx" ON "alert_acknowledgements"("company_id");

-- CreateIndex
CREATE UNIQUE INDEX "alert_acknowledgements_company_id_alert_key_key" ON "alert_acknowledgements"("company_id", "alert_key");

-- CreateIndex
CREATE INDEX "notifications_company_id_created_at_idx" ON "notifications"("company_id", "created_at" DESC);

-- CreateIndex
CREATE INDEX "service_item_prices_service_item_id_idx" ON "service_item_prices"("service_item_id");

-- CreateIndex
CREATE UNIQUE INDEX "trainings_previous_version_id_key" ON "trainings"("previous_version_id");

-- CreateIndex
CREATE INDEX "trainings_instructor_id_idx" ON "trainings"("instructor_id");

-- CreateIndex
CREATE INDEX "training_instructors_company_id_idx" ON "training_instructors"("company_id");

-- CreateIndex
CREATE UNIQUE INDEX "accounts_provider_providerAccountId_key" ON "accounts"("provider", "providerAccountId");

-- CreateIndex
CREATE UNIQUE INDEX "auth_users_email_key" ON "auth_users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "sessions_sessionToken_key" ON "sessions"("sessionToken");

-- CreateIndex
CREATE UNIQUE INDEX "verification_tokens_token_key" ON "verification_tokens"("token");

-- CreateIndex
CREATE UNIQUE INDEX "verification_tokens_identifier_token_key" ON "verification_tokens"("identifier", "token");

-- CreateIndex
CREATE UNIQUE INDEX "products_barcode_key" ON "products"("barcode");

-- CreateIndex
CREATE UNIQUE INDEX "products_company_id_code_key" ON "products"("company_id", "code");

-- CreateIndex
CREATE UNIQUE INDEX "suppliers_company_id_code_key" ON "suppliers"("company_id", "code");

-- CreateIndex
CREATE UNIQUE INDEX "suppliers_company_id_tax_id_key" ON "suppliers"("company_id", "tax_id");

-- CreateIndex
CREATE INDEX "supplier_credit_applications_company_id_supplier_id_idx" ON "supplier_credit_applications"("company_id", "supplier_id");

-- CreateIndex
CREATE INDEX "supplier_credit_applications_invoice_id_idx" ON "supplier_credit_applications"("invoice_id");

-- CreateIndex
CREATE INDEX "credit_note_applications_company_id_supplier_id_idx" ON "credit_note_applications"("company_id", "supplier_id");

-- CreateIndex
CREATE INDEX "credit_note_applications_credit_note_id_idx" ON "credit_note_applications"("credit_note_id");

-- CreateIndex
CREATE INDEX "credit_note_applications_invoice_id_idx" ON "credit_note_applications"("invoice_id");

-- CreateIndex
CREATE INDEX "credit_note_applications_payment_order_id_idx" ON "credit_note_applications"("payment_order_id");

-- CreateIndex
CREATE INDEX "supplier_payment_methods_supplier_id_idx" ON "supplier_payment_methods"("supplier_id");

-- CreateIndex
CREATE INDEX "supplier_payment_methods_company_id_supplier_id_idx" ON "supplier_payment_methods"("company_id", "supplier_id");

-- CreateIndex
CREATE UNIQUE INDEX "warehouses_company_id_code_key" ON "warehouses"("company_id", "code");

-- CreateIndex
CREATE UNIQUE INDEX "warehouse_stocks_warehouse_id_product_id_key" ON "warehouse_stocks"("warehouse_id", "product_id");

-- CreateIndex
CREATE INDEX "purchase_orders_company_id_status_idx" ON "purchase_orders"("company_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "purchase_orders_company_id_number_key" ON "purchase_orders"("company_id", "number");

-- CreateIndex
CREATE INDEX "purchase_order_attachments_purchase_order_id_idx" ON "purchase_order_attachments"("purchase_order_id");

-- CreateIndex
CREATE INDEX "purchase_order_installments_company_id_order_id_idx" ON "purchase_order_installments"("company_id", "order_id");

-- CreateIndex
CREATE UNIQUE INDEX "purchase_order_installments_order_id_number_key" ON "purchase_order_installments"("order_id", "number");

-- CreateIndex
CREATE INDEX "purchase_invoices_purchase_order_id_idx" ON "purchase_invoices"("purchase_order_id");

-- CreateIndex
CREATE UNIQUE INDEX "purchase_invoices_company_id_supplier_id_full_number_key" ON "purchase_invoices"("company_id", "supplier_id", "full_number");

-- CreateIndex
CREATE INDEX "purchase_invoice_other_charges_invoice_id_idx" ON "purchase_invoice_other_charges"("invoice_id");

-- CreateIndex
CREATE INDEX "receiving_notes_company_id_status_idx" ON "receiving_notes"("company_id", "status");

-- CreateIndex
CREATE INDEX "receiving_notes_purchase_order_id_idx" ON "receiving_notes"("purchase_order_id");

-- CreateIndex
CREATE INDEX "receiving_notes_purchase_invoice_id_idx" ON "receiving_notes"("purchase_invoice_id");

-- CreateIndex
CREATE UNIQUE INDEX "receiving_notes_company_id_number_key" ON "receiving_notes"("company_id", "number");

-- CreateIndex
CREATE INDEX "receiving_note_lines_purchase_invoice_line_id_idx" ON "receiving_note_lines"("purchase_invoice_line_id");

-- CreateIndex
CREATE INDEX "withdrawal_orders_company_id_status_idx" ON "withdrawal_orders"("company_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "withdrawal_orders_company_id_number_key" ON "withdrawal_orders"("company_id", "number");

-- CreateIndex
CREATE INDEX "cash_registers_company_id_status_idx" ON "cash_registers"("company_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "cash_registers_company_id_code_key" ON "cash_registers"("company_id", "code");

-- CreateIndex
CREATE INDEX "cash_register_sessions_company_id_status_idx" ON "cash_register_sessions"("company_id", "status");

-- CreateIndex
CREATE INDEX "cash_register_sessions_cash_register_id_status_idx" ON "cash_register_sessions"("cash_register_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "cash_register_sessions_cash_register_id_session_number_key" ON "cash_register_sessions"("cash_register_id", "session_number");

-- CreateIndex
CREATE INDEX "cash_movements_company_id_date_idx" ON "cash_movements"("company_id", "date");

-- CreateIndex
CREATE INDEX "cash_movements_session_id_type_idx" ON "cash_movements"("session_id", "type");

-- CreateIndex
CREATE INDEX "cash_movements_cash_register_id_date_idx" ON "cash_movements"("cash_register_id", "date");

-- CreateIndex
CREATE INDEX "cash_movements_payment_order_id_idx" ON "cash_movements"("payment_order_id");

-- CreateIndex
CREATE INDEX "bank_accounts_company_id_status_idx" ON "bank_accounts"("company_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "bank_accounts_company_id_account_number_key" ON "bank_accounts"("company_id", "account_number");

-- CreateIndex
CREATE INDEX "bank_movements_company_id_date_idx" ON "bank_movements"("company_id", "date");

-- CreateIndex
CREATE INDEX "bank_movements_bank_account_id_date_idx" ON "bank_movements"("bank_account_id", "date");

-- CreateIndex
CREATE INDEX "bank_movements_reconciled_idx" ON "bank_movements"("reconciled");

-- CreateIndex
CREATE INDEX "payment_orders_company_id_status_idx" ON "payment_orders"("company_id", "status");

-- CreateIndex
CREATE INDEX "payment_orders_supplier_id_status_idx" ON "payment_orders"("supplier_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "payment_orders_company_id_number_key" ON "payment_orders"("company_id", "number");

-- CreateIndex
CREATE UNIQUE INDEX "tax_types_company_code_unique" ON "tax_types"("company_id", "code");

-- CreateIndex
CREATE INDEX "purchase_invoice_perceptions_invoice_id_idx" ON "purchase_invoice_perceptions"("invoice_id");

-- CreateIndex
CREATE INDEX "purchase_invoice_perceptions_tax_type_id_idx" ON "purchase_invoice_perceptions"("tax_type_id");

-- CreateIndex
CREATE INDEX "payment_order_retentions_payment_order_id_idx" ON "payment_order_retentions"("payment_order_id");

-- CreateIndex
CREATE INDEX "payment_order_retentions_tax_type_id_idx" ON "payment_order_retentions"("tax_type_id");

-- CreateIndex
CREATE INDEX "payment_order_items_payment_order_id_idx" ON "payment_order_items"("payment_order_id");

-- CreateIndex
CREATE INDEX "payment_order_items_invoice_id_idx" ON "payment_order_items"("invoice_id");

-- CreateIndex
CREATE INDEX "payment_order_items_expense_id_idx" ON "payment_order_items"("expense_id");

-- CreateIndex
CREATE INDEX "payment_order_payments_payment_order_id_idx" ON "payment_order_payments"("payment_order_id");

-- CreateIndex
CREATE INDEX "payment_order_payments_supplier_payment_method_id_idx" ON "payment_order_payments"("supplier_payment_method_id");

-- CreateIndex
CREATE INDEX "payment_order_payments_check_id_idx" ON "payment_order_payments"("check_id");

-- CreateIndex
CREATE UNIQUE INDEX "checks_payment_order_payment_id_key" ON "checks"("payment_order_payment_id");

-- CreateIndex
CREATE UNIQUE INDEX "checks_bank_movement_id_key" ON "checks"("bank_movement_id");

-- CreateIndex
CREATE INDEX "checks_company_id_type_status_idx" ON "checks"("company_id", "type", "status");

-- CreateIndex
CREATE INDEX "checks_company_id_due_date_idx" ON "checks"("company_id", "due_date");

-- CreateIndex
CREATE INDEX "expense_categories_company_id_idx" ON "expense_categories"("company_id");

-- CreateIndex
CREATE UNIQUE INDEX "expense_categories_company_id_name_key" ON "expense_categories"("company_id", "name");

-- CreateIndex
CREATE INDEX "expenses_company_id_idx" ON "expenses"("company_id");

-- CreateIndex
CREATE INDEX "expenses_category_id_idx" ON "expenses"("category_id");

-- CreateIndex
CREATE INDEX "expenses_supplier_id_idx" ON "expenses"("supplier_id");

-- CreateIndex
CREATE INDEX "expenses_purchase_order_id_idx" ON "expenses"("purchase_order_id");

-- CreateIndex
CREATE INDEX "expenses_status_idx" ON "expenses"("status");

-- CreateIndex
CREATE UNIQUE INDEX "expenses_company_id_number_key" ON "expenses"("company_id", "number");

-- CreateIndex
CREATE INDEX "expense_attachments_expense_id_idx" ON "expense_attachments"("expense_id");

-- CreateIndex
CREATE INDEX "config_cct_company_id_cct_codigo_is_active_idx" ON "config_cct"("company_id", "cct_codigo", "is_active");

-- CreateIndex
CREATE UNIQUE INDEX "categoria_cct_config_cct_id_codigo_key" ON "categoria_cct"("config_cct_id", "codigo");

-- CreateIndex
CREATE UNIQUE INDEX "concepto_cct_config_cct_id_codigo_key" ON "concepto_cct"("config_cct_id", "codigo");

-- CreateIndex
CREATE UNIQUE INDEX "valor_concepto_categoria_concepto_cct_id_categoria_cct_id_key" ON "valor_concepto_categoria"("concepto_cct_id", "categoria_cct_id");

-- CreateIndex
CREATE UNIQUE INDEX "tope_imponible_codigo_vigencia_desde_key" ON "tope_imponible"("codigo", "vigencia_desde");

-- CreateIndex
CREATE UNIQUE INDEX "costo_equipo_vehicle_id_key" ON "costo_equipo"("vehicle_id");

-- CreateIndex
CREATE INDEX "exchange_rates_company_id_idx" ON "exchange_rates"("company_id");

-- CreateIndex
CREATE INDEX "exchange_rates_company_id_moneda_origen_moneda_destino_fech_idx" ON "exchange_rates"("company_id", "moneda_origen", "moneda_destino", "fecha");

-- CreateIndex
CREATE INDEX "indices_company_id_idx" ON "indices"("company_id");

-- CreateIndex
CREATE UNIQUE INDEX "indices_company_id_nombre_key" ON "indices"("company_id", "nombre");

-- CreateIndex
CREATE INDEX "index_values_indice_id_idx" ON "index_values"("indice_id");

-- CreateIndex
CREATE UNIQUE INDEX "index_values_indice_id_anio_mes_key" ON "index_values"("indice_id", "anio", "mes");

-- CreateIndex
CREATE UNIQUE INDEX "costo_tipo_equipo_company_id_type_id_key" ON "costo_tipo_equipo"("company_id", "type_id");

-- CreateIndex
CREATE INDEX "concepto_equipo_company_id_idx" ON "concepto_equipo"("company_id");

-- CreateIndex
CREATE UNIQUE INDEX "concepto_equipo_company_id_codigo_key" ON "concepto_equipo"("company_id", "codigo");

-- CreateIndex
CREATE INDEX "concepto_tipo_equipo_costo_tipo_equipo_id_idx" ON "concepto_tipo_equipo"("costo_tipo_equipo_id");

-- CreateIndex
CREATE UNIQUE INDEX "concepto_tipo_equipo_costo_tipo_equipo_id_concepto_equipo_i_key" ON "concepto_tipo_equipo"("costo_tipo_equipo_id", "concepto_equipo_id");

-- CreateIndex
CREATE UNIQUE INDEX "asignacion_equipo_servicio_servicio_id_vehicle_id_key" ON "asignacion_equipo_servicio"("servicio_id", "vehicle_id");

-- CreateIndex
CREATE UNIQUE INDEX "registro_combustible_servicio_id_vehicle_id_periodo_key" ON "registro_combustible"("servicio_id", "vehicle_id", "periodo");

-- CreateIndex
CREATE UNIQUE INDEX "composicion_costo_servicio_id_periodo_key" ON "composicion_costo"("servicio_id", "periodo");

-- CreateIndex
CREATE UNIQUE INDEX "output_composicion_composicion_id_tipo_output_id_key" ON "output_composicion"("composicion_id", "tipo_output_id");

-- CreateIndex
CREATE UNIQUE INDEX "tipo_output_servicio_servicio_id_codigo_key" ON "tipo_output_servicio"("servicio_id", "codigo");

-- CreateIndex
CREATE UNIQUE INDEX "formula_polinomica_servicio_id_key" ON "formula_polinomica"("servicio_id");

-- CreateIndex
CREATE UNIQUE INDEX "componente_formula_formula_id_codigo_key" ON "componente_formula"("formula_id", "codigo");

-- CreateIndex
CREATE UNIQUE INDEX "periodo_formula_polinomica_formula_id_periodo_key" ON "periodo_formula_polinomica"("formula_id", "periodo");

-- CreateIndex
CREATE UNIQUE INDEX "valor_componente_periodo_periodo_id_componente_id_key" ON "valor_componente_periodo"("periodo_id", "componente_id");

-- CreateIndex
CREATE UNIQUE INDEX "liquidacion_sueldo_employee_id_periodo_key" ON "liquidacion_sueldo"("employee_id", "periodo");

-- CreateIndex
CREATE INDEX "idx_support_ticket_views_user_id" ON "support_ticket_views"("user_id");

-- CreateIndex
CREATE UNIQUE INDEX "ai_provider_config_provider_key" ON "ai_provider_config"("provider");

-- CreateIndex
CREATE UNIQUE INDEX "sales_points_of_sale_company_id_number_key" ON "sales_points_of_sale"("company_id", "number");

-- CreateIndex
CREATE UNIQUE INDEX "sales_number_sequences_point_of_sale_id_voucher_type_key" ON "sales_number_sequences"("point_of_sale_id", "voucher_type");

-- CreateIndex
CREATE INDEX "sales_invoices_company_id_status_idx" ON "sales_invoices"("company_id", "status");

-- CreateIndex
CREATE INDEX "sales_invoices_customer_id_idx" ON "sales_invoices"("customer_id");

-- CreateIndex
CREATE INDEX "sales_invoices_original_invoice_id_idx" ON "sales_invoices"("original_invoice_id");

-- CreateIndex
CREATE UNIQUE INDEX "sales_invoices_point_of_sale_id_voucher_type_number_key" ON "sales_invoices"("point_of_sale_id", "voucher_type", "number");

-- CreateIndex
CREATE INDEX "sales_invoice_lines_invoice_id_idx" ON "sales_invoice_lines"("invoice_id");

-- CreateIndex
CREATE INDEX "sales_invoice_lines_service_item_id_idx" ON "sales_invoice_lines"("service_item_id");

-- CreateIndex
CREATE INDEX "sales_invoice_perceptions_invoice_id_idx" ON "sales_invoice_perceptions"("invoice_id");

-- CreateIndex
CREATE INDEX "sales_invoice_perceptions_tax_type_id_idx" ON "sales_invoice_perceptions"("tax_type_id");

-- CreateIndex
CREATE INDEX "sales_invoice_other_charges_invoice_id_idx" ON "sales_invoice_other_charges"("invoice_id");

-- CreateIndex
CREATE INDEX "receipts_company_id_status_idx" ON "receipts"("company_id", "status");

-- CreateIndex
CREATE INDEX "receipts_customer_id_idx" ON "receipts"("customer_id");

-- CreateIndex
CREATE UNIQUE INDEX "receipts_company_id_number_key" ON "receipts"("company_id", "number");

-- CreateIndex
CREATE INDEX "receipt_items_receipt_id_idx" ON "receipt_items"("receipt_id");

-- CreateIndex
CREATE INDEX "receipt_items_invoice_id_idx" ON "receipt_items"("invoice_id");

-- CreateIndex
CREATE INDEX "receipt_payments_receipt_id_idx" ON "receipt_payments"("receipt_id");

-- CreateIndex
CREATE INDEX "receipt_withholdings_receipt_id_idx" ON "receipt_withholdings"("receipt_id");

-- CreateIndex
CREATE INDEX "torque_specs_company_id_idx" ON "torque_specs"("company_id");

-- CreateIndex
CREATE INDEX "torque_specs_brand_id_idx" ON "torque_specs"("brand_id");

-- CreateIndex
CREATE UNIQUE INDEX "torque_specs_company_id_brand_id_configuration_key" ON "torque_specs"("company_id", "brand_id", "configuration");

-- CreateIndex
CREATE INDEX "torque_certificates_vehicle_id_idx" ON "torque_certificates"("vehicle_id");

-- CreateIndex
CREATE UNIQUE INDEX "torque_certificates_company_id_number_key" ON "torque_certificates"("company_id", "number");

-- CreateIndex
CREATE INDEX "torque_certificate_checks_certificate_id_idx" ON "torque_certificate_checks"("certificate_id");

-- CreateIndex
CREATE UNIQUE INDEX "user_table_preferences_user_id_table_id_key" ON "user_table_preferences"("user_id", "table_id");

-- AddForeignKey
ALTER TABLE "cities" ADD CONSTRAINT "cities_province_id_fkey" FOREIGN KEY ("province_id") REFERENCES "provinces"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "roles" ADD CONSTRAINT "roles_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "role_permissions" ADD CONSTRAINT "role_permissions_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "roles"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "role_permissions" ADD CONSTRAINT "role_permissions_permission_id_fkey" FOREIGN KEY ("permission_id") REFERENCES "permissions"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_roles" ADD CONSTRAINT "user_roles_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "profile"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_roles" ADD CONSTRAINT "user_roles_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_roles" ADD CONSTRAINT "user_roles_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "roles"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_roles" ADD CONSTRAINT "user_roles_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "profile"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notification_types" ADD CONSTRAINT "notification_types_required_permission_code_fkey" FOREIGN KEY ("required_permission_code") REFERENCES "permissions"("code") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notification_recipients" ADD CONSTRAINT "notification_recipients_notification_id_fkey" FOREIGN KEY ("notification_id") REFERENCES "notifications"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notification_recipients" ADD CONSTRAINT "notification_recipients_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "profile"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "auth_tokens" ADD CONSTRAINT "auth_tokens_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "profile"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "company" ADD CONSTRAINT "company_city_fkey" FOREIGN KEY ("city") REFERENCES "cities"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "company" ADD CONSTRAINT "company_province_id_fkey" FOREIGN KEY ("province_id") REFERENCES "provinces"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "company" ADD CONSTRAINT "company_owner_id_fkey" FOREIGN KEY ("owner_id") REFERENCES "profile"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "company" ADD CONSTRAINT "company_company_group_id_fkey" FOREIGN KEY ("company_group_id") REFERENCES "company_groups"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pdf_settings" ADD CONSTRAINT "pdf_settings_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pdf_email_settings" ADD CONSTRAINT "pdf_email_settings_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hierarchy" ADD CONSTRAINT "hierarchy_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employees" ADD CONSTRAINT "employees_birthplace_fkey" FOREIGN KEY ("birthplace") REFERENCES "countries"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employees" ADD CONSTRAINT "employees_city_fkey" FOREIGN KEY ("city") REFERENCES "cities"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employees" ADD CONSTRAINT "employees_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employees" ADD CONSTRAINT "employees_hierarchical_position_fkey" FOREIGN KEY ("hierarchical_position") REFERENCES "hierarchy"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employees" ADD CONSTRAINT "employees_province_fkey" FOREIGN KEY ("province") REFERENCES "provinces"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employees" ADD CONSTRAINT "employees_workflow_diagram_fkey" FOREIGN KEY ("workflow_diagram") REFERENCES "work-diagram"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employees" ADD CONSTRAINT "employees_category_id_fkey" FOREIGN KEY ("category_id") REFERENCES "category"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employees" ADD CONSTRAINT "employees_covenants_id_fkey" FOREIGN KEY ("covenants_id") REFERENCES "covenant"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employees" ADD CONSTRAINT "employees_guild_id_fkey" FOREIGN KEY ("guild_id") REFERENCES "guild"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "companies_employees" ADD CONSTRAINT "companies_employees_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "employees"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "companies_employees" ADD CONSTRAINT "companies_employees_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "brand_vehicles" ADD CONSTRAINT "brand_vehicles_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "model_vehicles" ADD CONSTRAINT "model_vehicles_brand_fkey" FOREIGN KEY ("brand") REFERENCES "brand_vehicles"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "model_vehicles" ADD CONSTRAINT "model_vehicles_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "type" ADD CONSTRAINT "type_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "vehicles" ADD CONSTRAINT "vehicles_type_of_vehicle_fkey" FOREIGN KEY ("type_of_vehicle") REFERENCES "types_of_vehicles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "vehicles" ADD CONSTRAINT "vehicles_brand_fkey" FOREIGN KEY ("brand") REFERENCES "brand_vehicles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "vehicles" ADD CONSTRAINT "vehicles_model_fkey" FOREIGN KEY ("model") REFERENCES "model_vehicles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "vehicles" ADD CONSTRAINT "vehicles_type_fkey" FOREIGN KEY ("type") REFERENCES "type"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "vehicles" ADD CONSTRAINT "vehicles_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "profile"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "vehicles" ADD CONSTRAINT "vehicles_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "work-diagram" ADD CONSTRAINT "work-diagram_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "types_of_contracts" ADD CONSTRAINT "types_of_contracts_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "document_types" ADD CONSTRAINT "document_types_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documents_employees" ADD CONSTRAINT "documents_employees_id_document_types_fkey" FOREIGN KEY ("id_document_types") REFERENCES "document_types"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documents_employees" ADD CONSTRAINT "documents_employees_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "profile"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documents_employees" ADD CONSTRAINT "documents_employees_applies_fkey" FOREIGN KEY ("applies") REFERENCES "employees"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documents_employees_logs" ADD CONSTRAINT "documents_employees_logs_documents_employees_id_fkey" FOREIGN KEY ("documents_employees_id") REFERENCES "documents_employees"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documents_equipment" ADD CONSTRAINT "documents_equipment_id_document_types_fkey" FOREIGN KEY ("id_document_types") REFERENCES "document_types"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documents_equipment" ADD CONSTRAINT "documents_equipment_applies_fkey" FOREIGN KEY ("applies") REFERENCES "vehicles"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documents_equipment" ADD CONSTRAINT "documents_equipment_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "profile"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "vtv_appointments" ADD CONSTRAINT "vtv_appointments_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "vtv_appointments" ADD CONSTRAINT "vtv_appointments_vehicle_id_fkey" FOREIGN KEY ("vehicle_id") REFERENCES "vehicles"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "vtv_appointments" ADD CONSTRAINT "vtv_appointments_document_equipment_id_fkey" FOREIGN KEY ("document_equipment_id") REFERENCES "documents_equipment"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "alert_acknowledgements" ADD CONSTRAINT "alert_acknowledgements_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "alert_acknowledgements" ADD CONSTRAINT "alert_acknowledgements_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "profile"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documents_equipment_logs" ADD CONSTRAINT "documents_equipment_logs_documents_equipment_id_fkey" FOREIGN KEY ("documents_equipment_id") REFERENCES "documents_equipment"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documents_company" ADD CONSTRAINT "documents_company_id_document_types_fkey" FOREIGN KEY ("id_document_types") REFERENCES "document_types"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documents_company" ADD CONSTRAINT "documents_company_applies_fkey" FOREIGN KEY ("applies") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documents_company" ADD CONSTRAINT "documents_company_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "profile"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_notification_type_code_fkey" FOREIGN KEY ("notification_type_code") REFERENCES "notification_types"("code") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "share_company_users" ADD CONSTRAINT "share_company_users_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "profile"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "share_company_users" ADD CONSTRAINT "share_company_users_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "share_company_users" ADD CONSTRAINT "share_company_users_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contractor_employee" ADD CONSTRAINT "contractor_employee_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "employees"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contractor_employee" ADD CONSTRAINT "contractor_employee_contractor_id_fkey" FOREIGN KEY ("contractor_id") REFERENCES "contractors"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contractor_equipment" ADD CONSTRAINT "contractor_equipment_equipment_id_fkey" FOREIGN KEY ("equipment_id") REFERENCES "vehicles"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contractor_equipment" ADD CONSTRAINT "contractor_equipment_contractor_id_fkey" FOREIGN KEY ("contractor_id") REFERENCES "customers"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "customers" ADD CONSTRAINT "customers_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contacts" ADD CONSTRAINT "contacts_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contacts" ADD CONSTRAINT "contacts_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "customer_services" ADD CONSTRAINT "customer_services_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "customer_services" ADD CONSTRAINT "customer_services_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "service_items" ADD CONSTRAINT "service_items_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "service_items" ADD CONSTRAINT "service_items_customer_service_id_fkey" FOREIGN KEY ("customer_service_id") REFERENCES "customer_services"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "service_items" ADD CONSTRAINT "service_items_item_measure_units_fkey" FOREIGN KEY ("item_measure_units") REFERENCES "measure_units"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "service_item_prices" ADD CONSTRAINT "service_item_prices_service_item_id_fkey" FOREIGN KEY ("service_item_id") REFERENCES "service_items"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "assing_customer" ADD CONSTRAINT "assing_customer_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "employees"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "assing_customer" ADD CONSTRAINT "assing_customer_equipment_id_fkey" FOREIGN KEY ("equipment_id") REFERENCES "vehicles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "custom_form" ADD CONSTRAINT "custom_form_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "form_answers" ADD CONSTRAINT "form_answers_form_id_fkey" FOREIGN KEY ("form_id") REFERENCES "custom_form"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hired_modules" ADD CONSTRAINT "hired_modules_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hired_modules" ADD CONSTRAINT "hired_modules_module_id_fkey" FOREIGN KEY ("module_id") REFERENCES "modules"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "guild" ADD CONSTRAINT "guild_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "covenant" ADD CONSTRAINT "covenant_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "covenant" ADD CONSTRAINT "covenant_guild_id_fkey" FOREIGN KEY ("guild_id") REFERENCES "guild"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "category" ADD CONSTRAINT "category_covenant_id_fkey" FOREIGN KEY ("covenant_id") REFERENCES "covenant"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "category_employee" ADD CONSTRAINT "category_employee_category_id_fkey" FOREIGN KEY ("category_id") REFERENCES "category"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "category_employee" ADD CONSTRAINT "category_employee_emplyee_id_fkey" FOREIGN KEY ("emplyee_id") REFERENCES "employees"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "diagram_type" ADD CONSTRAINT "diagram_type_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employees_diagram" ADD CONSTRAINT "employees_diagram_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "employees"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employees_diagram" ADD CONSTRAINT "employees_diagram_diagram_type_fkey" FOREIGN KEY ("diagram_type") REFERENCES "diagram_type"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "diagrams_logs" ADD CONSTRAINT "diagrams_logs_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "employees"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "diagrams_logs" ADD CONSTRAINT "diagrams_logs_diagram_id_fkey" FOREIGN KEY ("diagram_id") REFERENCES "diagram_type"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "diagrams_logs" ADD CONSTRAINT "diagrams_logs_modified_by_fkey" FOREIGN KEY ("modified_by") REFERENCES "profile"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "dailyreport" ADD CONSTRAINT "dailyreport_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "dailyreportrows" ADD CONSTRAINT "dailyreportrows_daily_report_id_fkey" FOREIGN KEY ("daily_report_id") REFERENCES "dailyreport"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "dailyreportrows" ADD CONSTRAINT "dailyreportrows_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "dailyreportrows" ADD CONSTRAINT "dailyreportrows_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "customer_services"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "dailyreportrows" ADD CONSTRAINT "dailyreportrows_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES "service_items"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "dailyreportemployeerelations" ADD CONSTRAINT "dailyreportemployeerelations_daily_report_row_id_fkey" FOREIGN KEY ("daily_report_row_id") REFERENCES "dailyreportrows"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "dailyreportemployeerelations" ADD CONSTRAINT "dailyreportemployeerelations_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "employees"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "dailyreportequipmentrelations" ADD CONSTRAINT "dailyreportequipmentrelations_daily_report_row_id_fkey" FOREIGN KEY ("daily_report_row_id") REFERENCES "dailyreportrows"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "dailyreportequipmentrelations" ADD CONSTRAINT "dailyreportequipmentrelations_equipment_id_fkey" FOREIGN KEY ("equipment_id") REFERENCES "vehicles"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "types_of_repairs" ADD CONSTRAINT "types_of_repairs_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "repair_solicitudes" ADD CONSTRAINT "repair_solicitudes_equipment_id_fkey" FOREIGN KEY ("equipment_id") REFERENCES "vehicles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "repair_solicitudes" ADD CONSTRAINT "repair_solicitudes_reparation_type_fkey" FOREIGN KEY ("reparation_type") REFERENCES "types_of_repairs"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "repair_solicitudes" ADD CONSTRAINT "repair_solicitudes_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "profile"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "repair_solicitudes" ADD CONSTRAINT "repair_solicitudes_mechanic_id_fkey" FOREIGN KEY ("mechanic_id") REFERENCES "profile"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "repair_solicitudes" ADD CONSTRAINT "repair_solicitudes_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "employees"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "repairlogs" ADD CONSTRAINT "repairlogs_repair_id_fkey" FOREIGN KEY ("repair_id") REFERENCES "repair_solicitudes"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "repairlogs" ADD CONSTRAINT "repairlogs_modified_by_user_fkey" FOREIGN KEY ("modified_by_user") REFERENCES "profile"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "repairlogs" ADD CONSTRAINT "repairlogs_modified_by_employee_fkey" FOREIGN KEY ("modified_by_employee") REFERENCES "employees"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "trainings" ADD CONSTRAINT "trainings_root_training_id_fkey" FOREIGN KEY ("root_training_id") REFERENCES "trainings"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "trainings" ADD CONSTRAINT "trainings_previous_version_id_fkey" FOREIGN KEY ("previous_version_id") REFERENCES "trainings"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "trainings" ADD CONSTRAINT "trainings_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "trainings" ADD CONSTRAINT "trainings_instructor_id_fkey" FOREIGN KEY ("instructor_id") REFERENCES "training_instructors"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "trainings" ADD CONSTRAINT "trainings_closed_by_fkey" FOREIGN KEY ("closed_by") REFERENCES "profile"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_instructors" ADD CONSTRAINT "training_instructors_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_materials" ADD CONSTRAINT "training_materials_training_id_fkey" FOREIGN KEY ("training_id") REFERENCES "trainings"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_questions" ADD CONSTRAINT "training_questions_training_id_fkey" FOREIGN KEY ("training_id") REFERENCES "trainings"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_question_options" ADD CONSTRAINT "training_question_options_question_id_fkey" FOREIGN KEY ("question_id") REFERENCES "training_questions"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_assignments" ADD CONSTRAINT "training_assignments_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "employees"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_assignments" ADD CONSTRAINT "training_assignments_training_id_fkey" FOREIGN KEY ("training_id") REFERENCES "trainings"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_attempts" ADD CONSTRAINT "training_attempts_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "employees"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_attempts" ADD CONSTRAINT "training_attempts_training_id_fkey" FOREIGN KEY ("training_id") REFERENCES "trainings"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_attempt_answers" ADD CONSTRAINT "training_attempt_answers_attempt_id_fkey" FOREIGN KEY ("attempt_id") REFERENCES "training_attempts"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_attempt_answers" ADD CONSTRAINT "training_attempt_answers_question_id_fkey" FOREIGN KEY ("question_id") REFERENCES "training_questions"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_attempt_answers" ADD CONSTRAINT "training_attempt_answers_selected_option_id_fkey" FOREIGN KEY ("selected_option_id") REFERENCES "training_question_options"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_tag_assignments" ADD CONSTRAINT "training_tag_assignments_training_id_fkey" FOREIGN KEY ("training_id") REFERENCES "trainings"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_tag_assignments" ADD CONSTRAINT "training_tag_assignments_tag_id_fkey" FOREIGN KEY ("tag_id") REFERENCES "training_tags"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_material_readings" ADD CONSTRAINT "training_material_readings_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "employees"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_material_readings" ADD CONSTRAINT "training_material_readings_material_id_fkey" FOREIGN KEY ("material_id") REFERENCES "training_materials"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_material_readings" ADD CONSTRAINT "training_material_readings_training_id_fkey" FOREIGN KEY ("training_id") REFERENCES "trainings"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employee_material_progress" ADD CONSTRAINT "employee_material_progress_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "employees"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employee_material_progress" ADD CONSTRAINT "employee_material_progress_material_id_fkey" FOREIGN KEY ("material_id") REFERENCES "training_materials"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hse_doc_types" ADD CONSTRAINT "hse_doc_types_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hse_documents" ADD CONSTRAINT "hse_documents_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hse_documents" ADD CONSTRAINT "hse_documents_docs_types_fkey" FOREIGN KEY ("docs_types") REFERENCES "hse_doc_types"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hse_document_assignments" ADD CONSTRAINT "hse_document_assignments_document_id_fkey" FOREIGN KEY ("document_id") REFERENCES "hse_documents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hse_document_assignments" ADD CONSTRAINT "hse_document_assignments_assignee_id_fkey" FOREIGN KEY ("assignee_id") REFERENCES "employees"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hse_document_assignment_versions" ADD CONSTRAINT "hse_document_assignment_versions_assignment_id_fkey" FOREIGN KEY ("assignment_id") REFERENCES "hse_document_assignments"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hse_document_assignment_versions" ADD CONSTRAINT "hse_document_assignment_versions_document_version_id_fkey" FOREIGN KEY ("document_version_id") REFERENCES "hse_document_versions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hse_document_assignment_versions" ADD CONSTRAINT "hse_document_assignment_versions_assignee_id_fkey" FOREIGN KEY ("assignee_id") REFERENCES "employees"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hse_document_versions" ADD CONSTRAINT "hse_document_versions_document_id_fkey" FOREIGN KEY ("document_id") REFERENCES "hse_documents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hse_document_tag_assignments" ADD CONSTRAINT "hse_document_tag_assignments_document_id_fkey" FOREIGN KEY ("document_id") REFERENCES "hse_documents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hse_document_tag_assignments" ADD CONSTRAINT "hse_document_tag_assignments_tag_id_fkey" FOREIGN KEY ("tag_id") REFERENCES "training_tags"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hse_document_tags" ADD CONSTRAINT "hse_document_tags_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hse_document_type_assignmente" ADD CONSTRAINT "hse_document_type_assignmente_document_id_fkey" FOREIGN KEY ("document_id") REFERENCES "hse_documents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hse_document_type_assignmente" ADD CONSTRAINT "hse_document_type_assignmente_docType_id_fkey" FOREIGN KEY ("docType_id") REFERENCES "training_tags"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "accounts" ADD CONSTRAINT "accounts_userId_fkey" FOREIGN KEY ("userId") REFERENCES "auth_users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sessions" ADD CONSTRAINT "sessions_userId_fkey" FOREIGN KEY ("userId") REFERENCES "auth_users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "products" ADD CONSTRAINT "products_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "suppliers" ADD CONSTRAINT "suppliers_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "supplier_credit_applications" ADD CONSTRAINT "supplier_credit_applications_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "supplier_credit_applications" ADD CONSTRAINT "supplier_credit_applications_supplier_id_fkey" FOREIGN KEY ("supplier_id") REFERENCES "suppliers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "supplier_credit_applications" ADD CONSTRAINT "supplier_credit_applications_invoice_id_fkey" FOREIGN KEY ("invoice_id") REFERENCES "purchase_invoices"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "credit_note_applications" ADD CONSTRAINT "credit_note_applications_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "credit_note_applications" ADD CONSTRAINT "credit_note_applications_supplier_id_fkey" FOREIGN KEY ("supplier_id") REFERENCES "suppliers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "credit_note_applications" ADD CONSTRAINT "credit_note_applications_credit_note_id_fkey" FOREIGN KEY ("credit_note_id") REFERENCES "purchase_invoices"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "credit_note_applications" ADD CONSTRAINT "credit_note_applications_invoice_id_fkey" FOREIGN KEY ("invoice_id") REFERENCES "purchase_invoices"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "credit_note_applications" ADD CONSTRAINT "credit_note_applications_payment_order_id_fkey" FOREIGN KEY ("payment_order_id") REFERENCES "payment_orders"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "supplier_payment_methods" ADD CONSTRAINT "supplier_payment_methods_supplier_id_fkey" FOREIGN KEY ("supplier_id") REFERENCES "suppliers"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "supplier_payment_methods" ADD CONSTRAINT "supplier_payment_methods_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "warehouses" ADD CONSTRAINT "warehouses_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "warehouse_stocks" ADD CONSTRAINT "warehouse_stocks_warehouse_id_fkey" FOREIGN KEY ("warehouse_id") REFERENCES "warehouses"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "warehouse_stocks" ADD CONSTRAINT "warehouse_stocks_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_warehouse_id_fkey" FOREIGN KEY ("warehouse_id") REFERENCES "warehouses"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_orders" ADD CONSTRAINT "purchase_orders_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_orders" ADD CONSTRAINT "purchase_orders_supplier_id_fkey" FOREIGN KEY ("supplier_id") REFERENCES "suppliers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_order_attachments" ADD CONSTRAINT "purchase_order_attachments_purchase_order_id_fkey" FOREIGN KEY ("purchase_order_id") REFERENCES "purchase_orders"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_order_lines" ADD CONSTRAINT "purchase_order_lines_order_id_fkey" FOREIGN KEY ("order_id") REFERENCES "purchase_orders"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_order_lines" ADD CONSTRAINT "purchase_order_lines_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_order_installments" ADD CONSTRAINT "purchase_order_installments_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_order_installments" ADD CONSTRAINT "purchase_order_installments_order_id_fkey" FOREIGN KEY ("order_id") REFERENCES "purchase_orders"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_order_installments" ADD CONSTRAINT "purchase_order_installments_purchase_invoice_id_fkey" FOREIGN KEY ("purchase_invoice_id") REFERENCES "purchase_invoices"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_invoices" ADD CONSTRAINT "purchase_invoices_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_invoices" ADD CONSTRAINT "purchase_invoices_supplier_id_fkey" FOREIGN KEY ("supplier_id") REFERENCES "suppliers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_invoices" ADD CONSTRAINT "purchase_invoices_purchase_order_id_fkey" FOREIGN KEY ("purchase_order_id") REFERENCES "purchase_orders"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_invoices" ADD CONSTRAINT "purchase_invoices_original_invoice_id_fkey" FOREIGN KEY ("original_invoice_id") REFERENCES "purchase_invoices"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_invoice_other_charges" ADD CONSTRAINT "purchase_invoice_other_charges_invoice_id_fkey" FOREIGN KEY ("invoice_id") REFERENCES "purchase_invoices"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_invoice_lines" ADD CONSTRAINT "purchase_invoice_lines_invoice_id_fkey" FOREIGN KEY ("invoice_id") REFERENCES "purchase_invoices"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_invoice_lines" ADD CONSTRAINT "purchase_invoice_lines_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_invoice_lines" ADD CONSTRAINT "purchase_invoice_lines_purchase_order_line_id_fkey" FOREIGN KEY ("purchase_order_line_id") REFERENCES "purchase_order_lines"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receiving_notes" ADD CONSTRAINT "receiving_notes_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receiving_notes" ADD CONSTRAINT "receiving_notes_supplier_id_fkey" FOREIGN KEY ("supplier_id") REFERENCES "suppliers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receiving_notes" ADD CONSTRAINT "receiving_notes_warehouse_id_fkey" FOREIGN KEY ("warehouse_id") REFERENCES "warehouses"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receiving_notes" ADD CONSTRAINT "receiving_notes_purchase_order_id_fkey" FOREIGN KEY ("purchase_order_id") REFERENCES "purchase_orders"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receiving_notes" ADD CONSTRAINT "receiving_notes_purchase_invoice_id_fkey" FOREIGN KEY ("purchase_invoice_id") REFERENCES "purchase_invoices"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receiving_note_lines" ADD CONSTRAINT "receiving_note_lines_receiving_note_id_fkey" FOREIGN KEY ("receiving_note_id") REFERENCES "receiving_notes"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receiving_note_lines" ADD CONSTRAINT "receiving_note_lines_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receiving_note_lines" ADD CONSTRAINT "receiving_note_lines_purchase_order_line_id_fkey" FOREIGN KEY ("purchase_order_line_id") REFERENCES "purchase_order_lines"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receiving_note_lines" ADD CONSTRAINT "receiving_note_lines_purchase_invoice_line_id_fkey" FOREIGN KEY ("purchase_invoice_line_id") REFERENCES "purchase_invoice_lines"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "withdrawal_orders" ADD CONSTRAINT "withdrawal_orders_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "withdrawal_orders" ADD CONSTRAINT "withdrawal_orders_warehouse_id_fkey" FOREIGN KEY ("warehouse_id") REFERENCES "warehouses"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "withdrawal_orders" ADD CONSTRAINT "withdrawal_orders_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "employees"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "withdrawal_orders" ADD CONSTRAINT "withdrawal_orders_vehicle_id_fkey" FOREIGN KEY ("vehicle_id") REFERENCES "vehicles"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "withdrawal_order_lines" ADD CONSTRAINT "withdrawal_order_lines_order_id_fkey" FOREIGN KEY ("order_id") REFERENCES "withdrawal_orders"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "withdrawal_order_lines" ADD CONSTRAINT "withdrawal_order_lines_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash_registers" ADD CONSTRAINT "cash_registers_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash_register_sessions" ADD CONSTRAINT "cash_register_sessions_cash_register_id_fkey" FOREIGN KEY ("cash_register_id") REFERENCES "cash_registers"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash_register_sessions" ADD CONSTRAINT "cash_register_sessions_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash_movements" ADD CONSTRAINT "cash_movements_session_id_fkey" FOREIGN KEY ("session_id") REFERENCES "cash_register_sessions"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash_movements" ADD CONSTRAINT "cash_movements_cash_register_id_fkey" FOREIGN KEY ("cash_register_id") REFERENCES "cash_registers"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash_movements" ADD CONSTRAINT "cash_movements_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash_movements" ADD CONSTRAINT "cash_movements_purchase_invoice_id_fkey" FOREIGN KEY ("purchase_invoice_id") REFERENCES "purchase_invoices"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash_movements" ADD CONSTRAINT "cash_movements_payment_order_id_fkey" FOREIGN KEY ("payment_order_id") REFERENCES "payment_orders"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "bank_accounts" ADD CONSTRAINT "bank_accounts_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "bank_movements" ADD CONSTRAINT "bank_movements_bank_account_id_fkey" FOREIGN KEY ("bank_account_id") REFERENCES "bank_accounts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "bank_movements" ADD CONSTRAINT "bank_movements_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "bank_movements" ADD CONSTRAINT "bank_movements_payment_order_id_fkey" FOREIGN KEY ("payment_order_id") REFERENCES "payment_orders"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payment_orders" ADD CONSTRAINT "payment_orders_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payment_orders" ADD CONSTRAINT "payment_orders_supplier_id_fkey" FOREIGN KEY ("supplier_id") REFERENCES "suppliers"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tax_types" ADD CONSTRAINT "tax_types_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_invoice_perceptions" ADD CONSTRAINT "purchase_invoice_perceptions_invoice_id_fkey" FOREIGN KEY ("invoice_id") REFERENCES "purchase_invoices"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_invoice_perceptions" ADD CONSTRAINT "purchase_invoice_perceptions_tax_type_id_fkey" FOREIGN KEY ("tax_type_id") REFERENCES "tax_types"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payment_order_retentions" ADD CONSTRAINT "payment_order_retentions_payment_order_id_fkey" FOREIGN KEY ("payment_order_id") REFERENCES "payment_orders"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payment_order_retentions" ADD CONSTRAINT "payment_order_retentions_tax_type_id_fkey" FOREIGN KEY ("tax_type_id") REFERENCES "tax_types"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "retention_certificate_sequences" ADD CONSTRAINT "retention_certificate_sequences_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "retention_certificate_sequences" ADD CONSTRAINT "retention_certificate_sequences_tax_type_id_fkey" FOREIGN KEY ("tax_type_id") REFERENCES "tax_types"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payment_order_items" ADD CONSTRAINT "payment_order_items_payment_order_id_fkey" FOREIGN KEY ("payment_order_id") REFERENCES "payment_orders"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payment_order_items" ADD CONSTRAINT "payment_order_items_invoice_id_fkey" FOREIGN KEY ("invoice_id") REFERENCES "purchase_invoices"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payment_order_items" ADD CONSTRAINT "payment_order_items_expense_id_fkey" FOREIGN KEY ("expense_id") REFERENCES "expenses"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payment_order_payments" ADD CONSTRAINT "payment_order_payments_payment_order_id_fkey" FOREIGN KEY ("payment_order_id") REFERENCES "payment_orders"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payment_order_payments" ADD CONSTRAINT "payment_order_payments_cash_register_id_fkey" FOREIGN KEY ("cash_register_id") REFERENCES "cash_registers"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payment_order_payments" ADD CONSTRAINT "payment_order_payments_bank_account_id_fkey" FOREIGN KEY ("bank_account_id") REFERENCES "bank_accounts"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payment_order_payments" ADD CONSTRAINT "payment_order_payments_supplier_payment_method_id_fkey" FOREIGN KEY ("supplier_payment_method_id") REFERENCES "supplier_payment_methods"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payment_order_payments" ADD CONSTRAINT "payment_order_payments_check_id_fkey" FOREIGN KEY ("check_id") REFERENCES "checks"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "checks" ADD CONSTRAINT "checks_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "checks" ADD CONSTRAINT "checks_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "checks" ADD CONSTRAINT "checks_supplier_id_fkey" FOREIGN KEY ("supplier_id") REFERENCES "suppliers"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "checks" ADD CONSTRAINT "checks_bank_account_id_fkey" FOREIGN KEY ("bank_account_id") REFERENCES "bank_accounts"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "checks" ADD CONSTRAINT "checks_bank_movement_id_fkey" FOREIGN KEY ("bank_movement_id") REFERENCES "bank_movements"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "checks" ADD CONSTRAINT "checks_payment_order_payment_id_fkey" FOREIGN KEY ("payment_order_payment_id") REFERENCES "payment_order_payments"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "expense_categories" ADD CONSTRAINT "expense_categories_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "expenses" ADD CONSTRAINT "expenses_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "expenses" ADD CONSTRAINT "expenses_category_id_fkey" FOREIGN KEY ("category_id") REFERENCES "expense_categories"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "expenses" ADD CONSTRAINT "expenses_supplier_id_fkey" FOREIGN KEY ("supplier_id") REFERENCES "suppliers"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "expenses" ADD CONSTRAINT "expenses_purchase_order_id_fkey" FOREIGN KEY ("purchase_order_id") REFERENCES "purchase_orders"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "expense_attachments" ADD CONSTRAINT "expense_attachments_expense_id_fkey" FOREIGN KEY ("expense_id") REFERENCES "expenses"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "config_cct" ADD CONSTRAINT "config_cct_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "categoria_cct" ADD CONSTRAINT "categoria_cct_config_cct_id_fkey" FOREIGN KEY ("config_cct_id") REFERENCES "config_cct"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "concepto_cct" ADD CONSTRAINT "concepto_cct_config_cct_id_fkey" FOREIGN KEY ("config_cct_id") REFERENCES "config_cct"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "valor_concepto_categoria" ADD CONSTRAINT "valor_concepto_categoria_concepto_cct_id_fkey" FOREIGN KEY ("concepto_cct_id") REFERENCES "concepto_cct"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "valor_concepto_categoria" ADD CONSTRAINT "valor_concepto_categoria_categoria_cct_id_fkey" FOREIGN KEY ("categoria_cct_id") REFERENCES "categoria_cct"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "costo_equipo" ADD CONSTRAINT "costo_equipo_vehicle_id_fkey" FOREIGN KEY ("vehicle_id") REFERENCES "vehicles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "costo_equipo" ADD CONSTRAINT "costo_equipo_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "exchange_rates" ADD CONSTRAINT "exchange_rates_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "indices" ADD CONSTRAINT "indices_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "index_values" ADD CONSTRAINT "index_values_indice_id_fkey" FOREIGN KEY ("indice_id") REFERENCES "indices"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "costo_tipo_equipo" ADD CONSTRAINT "costo_tipo_equipo_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "costo_tipo_equipo" ADD CONSTRAINT "costo_tipo_equipo_type_id_fkey" FOREIGN KEY ("type_id") REFERENCES "type"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "concepto_equipo" ADD CONSTRAINT "concepto_equipo_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "concepto_equipo" ADD CONSTRAINT "concepto_equipo_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "concepto_equipo" ADD CONSTRAINT "concepto_equipo_indice_id_fkey" FOREIGN KEY ("indice_id") REFERENCES "indices"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "concepto_tipo_equipo" ADD CONSTRAINT "concepto_tipo_equipo_costo_tipo_equipo_id_fkey" FOREIGN KEY ("costo_tipo_equipo_id") REFERENCES "costo_tipo_equipo"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "concepto_tipo_equipo" ADD CONSTRAINT "concepto_tipo_equipo_concepto_equipo_id_fkey" FOREIGN KEY ("concepto_equipo_id") REFERENCES "concepto_equipo"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "servicio_contrato" ADD CONSTRAINT "servicio_contrato_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "servicio_contrato" ADD CONSTRAINT "servicio_contrato_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "servicio_contrato" ADD CONSTRAINT "servicio_contrato_config_cct_id_fkey" FOREIGN KEY ("config_cct_id") REFERENCES "config_cct"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "asignacion_mod" ADD CONSTRAINT "asignacion_mod_servicio_id_fkey" FOREIGN KEY ("servicio_id") REFERENCES "servicio_contrato"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "asignacion_mod" ADD CONSTRAINT "asignacion_mod_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "employees"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "asignacion_mod" ADD CONSTRAINT "asignacion_mod_categoria_cct_id_fkey" FOREIGN KEY ("categoria_cct_id") REFERENCES "categoria_cct"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "asignacion_equipo_servicio" ADD CONSTRAINT "asignacion_equipo_servicio_servicio_id_fkey" FOREIGN KEY ("servicio_id") REFERENCES "servicio_contrato"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "asignacion_equipo_servicio" ADD CONSTRAINT "asignacion_equipo_servicio_vehicle_id_fkey" FOREIGN KEY ("vehicle_id") REFERENCES "vehicles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "item_ocp" ADD CONSTRAINT "item_ocp_servicio_id_fkey" FOREIGN KEY ("servicio_id") REFERENCES "servicio_contrato"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "registro_combustible" ADD CONSTRAINT "registro_combustible_servicio_id_fkey" FOREIGN KEY ("servicio_id") REFERENCES "servicio_contrato"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "registro_combustible" ADD CONSTRAINT "registro_combustible_vehicle_id_fkey" FOREIGN KEY ("vehicle_id") REFERENCES "vehicles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "composicion_costo" ADD CONSTRAINT "composicion_costo_servicio_id_fkey" FOREIGN KEY ("servicio_id") REFERENCES "servicio_contrato"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "composicion_costo" ADD CONSTRAINT "composicion_costo_config_cct_id_fkey" FOREIGN KEY ("config_cct_id") REFERENCES "config_cct"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "output_composicion" ADD CONSTRAINT "output_composicion_composicion_id_fkey" FOREIGN KEY ("composicion_id") REFERENCES "composicion_costo"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "output_composicion" ADD CONSTRAINT "output_composicion_tipo_output_id_fkey" FOREIGN KEY ("tipo_output_id") REFERENCES "tipo_output_servicio"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tipo_output_servicio" ADD CONSTRAINT "tipo_output_servicio_servicio_id_fkey" FOREIGN KEY ("servicio_id") REFERENCES "servicio_contrato"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "formula_polinomica" ADD CONSTRAINT "formula_polinomica_servicio_id_fkey" FOREIGN KEY ("servicio_id") REFERENCES "servicio_contrato"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "componente_formula" ADD CONSTRAINT "componente_formula_formula_id_fkey" FOREIGN KEY ("formula_id") REFERENCES "formula_polinomica"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "periodo_formula_polinomica" ADD CONSTRAINT "periodo_formula_polinomica_formula_id_fkey" FOREIGN KEY ("formula_id") REFERENCES "formula_polinomica"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "periodo_formula_polinomica" ADD CONSTRAINT "periodo_formula_polinomica_servicio_id_fkey" FOREIGN KEY ("servicio_id") REFERENCES "servicio_contrato"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "valor_componente_periodo" ADD CONSTRAINT "valor_componente_periodo_periodo_id_fkey" FOREIGN KEY ("periodo_id") REFERENCES "periodo_formula_polinomica"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "valor_componente_periodo" ADD CONSTRAINT "valor_componente_periodo_componente_id_fkey" FOREIGN KEY ("componente_id") REFERENCES "componente_formula"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "liquidacion_sueldo" ADD CONSTRAINT "liquidacion_sueldo_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "liquidacion_sueldo" ADD CONSTRAINT "liquidacion_sueldo_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "employees"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "liquidacion_sueldo" ADD CONSTRAINT "liquidacion_sueldo_config_cct_id_fkey" FOREIGN KEY ("config_cct_id") REFERENCES "config_cct"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "liquidacion_sueldo" ADD CONSTRAINT "liquidacion_sueldo_categoria_cct_id_fkey" FOREIGN KEY ("categoria_cct_id") REFERENCES "categoria_cct"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sales_points_of_sale" ADD CONSTRAINT "sales_points_of_sale_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sales_number_sequences" ADD CONSTRAINT "sales_number_sequences_point_of_sale_id_fkey" FOREIGN KEY ("point_of_sale_id") REFERENCES "sales_points_of_sale"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sales_invoices" ADD CONSTRAINT "sales_invoices_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sales_invoices" ADD CONSTRAINT "sales_invoices_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sales_invoices" ADD CONSTRAINT "sales_invoices_point_of_sale_id_fkey" FOREIGN KEY ("point_of_sale_id") REFERENCES "sales_points_of_sale"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sales_invoices" ADD CONSTRAINT "sales_invoices_original_invoice_id_fkey" FOREIGN KEY ("original_invoice_id") REFERENCES "sales_invoices"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sales_invoice_lines" ADD CONSTRAINT "sales_invoice_lines_invoice_id_fkey" FOREIGN KEY ("invoice_id") REFERENCES "sales_invoices"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sales_invoice_lines" ADD CONSTRAINT "sales_invoice_lines_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sales_invoice_lines" ADD CONSTRAINT "sales_invoice_lines_service_item_id_fkey" FOREIGN KEY ("service_item_id") REFERENCES "service_items"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sales_invoice_perceptions" ADD CONSTRAINT "sales_invoice_perceptions_invoice_id_fkey" FOREIGN KEY ("invoice_id") REFERENCES "sales_invoices"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sales_invoice_perceptions" ADD CONSTRAINT "sales_invoice_perceptions_tax_type_id_fkey" FOREIGN KEY ("tax_type_id") REFERENCES "tax_types"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sales_invoice_other_charges" ADD CONSTRAINT "sales_invoice_other_charges_invoice_id_fkey" FOREIGN KEY ("invoice_id") REFERENCES "sales_invoices"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receipts" ADD CONSTRAINT "receipts_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receipts" ADD CONSTRAINT "receipts_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receipt_items" ADD CONSTRAINT "receipt_items_receipt_id_fkey" FOREIGN KEY ("receipt_id") REFERENCES "receipts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receipt_items" ADD CONSTRAINT "receipt_items_invoice_id_fkey" FOREIGN KEY ("invoice_id") REFERENCES "sales_invoices"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receipt_payments" ADD CONSTRAINT "receipt_payments_receipt_id_fkey" FOREIGN KEY ("receipt_id") REFERENCES "receipts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receipt_withholdings" ADD CONSTRAINT "receipt_withholdings_receipt_id_fkey" FOREIGN KEY ("receipt_id") REFERENCES "receipts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "torque_specs" ADD CONSTRAINT "torque_specs_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "torque_specs" ADD CONSTRAINT "torque_specs_brand_id_fkey" FOREIGN KEY ("brand_id") REFERENCES "brand_vehicles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "torque_certificates" ADD CONSTRAINT "torque_certificates_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "company"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "torque_certificates" ADD CONSTRAINT "torque_certificates_vehicle_id_fkey" FOREIGN KEY ("vehicle_id") REFERENCES "vehicles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "torque_certificates" ADD CONSTRAINT "torque_certificates_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "profile"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "torque_certificate_checks" ADD CONSTRAINT "torque_certificate_checks_certificate_id_fkey" FOREIGN KEY ("certificate_id") REFERENCES "torque_certificates"("id") ON DELETE CASCADE ON UPDATE CASCADE;
