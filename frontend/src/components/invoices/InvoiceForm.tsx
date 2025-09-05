// src/components/invoices/InvoiceForm.tsx
import React, { useState } from "react";
import { useForm, useFieldArray } from "react-hook-form";
import { useMutation } from "@tanstack/react-query";
import {
  Plus,
  Trash2,
  Calendar as CalendarIcon,
  Save,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import {
  DialogHeader,
  DialogTitle,
  DialogDescription,
  DialogFooter,
} from "@/components/ui/dialog";
import { Calendar } from "@/components/ui/calendar";
import {
  Popover,
  PopoverContent,
  PopoverTrigger,
} from "@/components/ui/popover";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { api, Invoice, InvoiceItem } from "@/lib/api";
import { toast } from "@/hooks/use-toast";
import { format } from "date-fns";
import { fr } from "date-fns/locale";
import { cn } from "@/lib/utils";

interface InvoiceFormProps {
  invoice?: Invoice;
  onSuccess: () => void;
}

interface FormData {
  number: string;
  date: Date;
  dueDate?: Date;
  clientName: string;
  clientEmail: string;
  clientAddress: string;
  status: "draft" | "sent" | "paid" | "overdue";
  items: InvoiceItem[];
  notes: string;
  currency: string;
}

const InvoiceForm: React.FC<InvoiceFormProps> = ({ invoice, onSuccess }) => {
  const isEditing = !!invoice;
  const [isDatePickerOpen, setIsDatePickerOpen] = useState(false);
  const [isDueDatePickerOpen, setIsDueDatePickerOpen] = useState(false);

  const {
    register,
    control,
    handleSubmit,
    watch,
    setValue,
    formState: { errors, isValid },
  } = useForm<FormData>({
    defaultValues: {
      number: invoice?.number || "",
      date: invoice ? new Date(invoice.date) : new Date(),
      dueDate: invoice?.dueDate ? new Date(invoice.dueDate) : undefined,
      clientName: invoice?.clientName || "",
      clientEmail: invoice?.clientEmail || "",
      clientAddress: invoice?.clientAddress || "",
      status: invoice?.status || "draft",
      items: invoice?.items || [{ description: "", quantity: 1, unitPrice: 0 }],
      notes: invoice?.notes || "",
      currency: invoice?.currency || "EUR",
    },
  });

  const { fields, append, remove } = useFieldArray({
    control,
    name: "items",
  });

  const watchedItems = watch("items");
  const watchedDate = watch("date");
  const watchedDueDate = watch("dueDate");

  // Calculer le total automatiquement
  const calculateTotal = () => {
    return watchedItems.reduce((sum, item) => {
      return sum + item.quantity * item.unitPrice;
    }, 0);
  };
  const total = calculateTotal();

  // API mutations
  const createMutation = useMutation({
    mutationFn: (data: Partial<Invoice>) => api.post("invoices", data),
    onSuccess: () => {
      toast({
        title: "Succès",
        description: "La facture a été créée avec succès.",
      });
      onSuccess();
    },
    onError: (err: any) => {
      toast({
        variant: "destructive",
        title: "Erreur",
        description:
          err.details?.error || "Impossible de créer la facture.",
      });
    },
  });

  const updateMutation = useMutation({
    mutationFn: (data: Partial<Invoice>) =>
      api.put(`invoices/${invoice!.id}`, data),
    onSuccess: () => {
      toast({
        title: "Succès",
        description: "La facture a été mise à jour avec succès.",
      });
      onSuccess();
    },
    onError: (err: any) => {
      toast({
        variant: "destructive",
        title: "Erreur",
        description:
          err.details?.error || "Impossible de modifier la facture.",
      });
    },
  });

  // Soumission du formulaire
  const onSubmit = (data: FormData) => {
    const invoiceData = {
      ...data,
      date: format(data.date, "yyyy-MM-dd"),
      dueDate: data.dueDate ? format(data.dueDate, "yyyy-MM-dd") : undefined,
      total,
    };
    if (isEditing) {
      updateMutation.mutate(invoiceData);
    } else {
      createMutation.mutate(invoiceData);
    }
  };

  // Gestion des articles
  const addItem = () => {
    append({ description: "", quantity: 1, unitPrice: 0 });
  };
  const removeItem = (index: number) => {
    if (fields.length > 1) {
      remove(index);
    }
  };

  // Formatage des devises
  const formatCurrency = (amount: number, currency: string = "EUR") => {
    let code = currency;
    if (currency === "FCFA") code = "XOF"; // Mapping correct

    const formatted = new Intl.NumberFormat("fr-FR", {
      style: "currency",
      currency: code,
    }).format(amount);

    // Afficher "F CFA" au lieu de "XOF"
    return currency === "FCFA"
      ? formatted.replace("XOF", "F CFA")
      : formatted;
  };

  const getStatusLabel = (status: string) =>
    (
      {
        draft: "Brouillon",
        sent: "Envoyée",
        paid: "Payée",
        overdue: "En retard",
      } as Record<string, string>
    )[status] || status;

  const getStatusColor = (status: string) =>
    (
      {
        draft: "bg-gray-100 text-gray-800",
        sent: "bg-blue-100 text-blue-800",
        paid: "bg-green-100 text-green-800",
        overdue: "bg-red-100 text-red-800",
      } as Record<string, string>
    )[status] || "bg-gray-100 text-gray-800";

  return (
    <form onSubmit={handleSubmit(onSubmit)} className="space-y-6">
      {/* Header */}
      <DialogHeader>
        <DialogTitle className="flex items-center space-x-2">
          <span>{isEditing ? "Modifier la facture" : "Nouvelle facture"}</span>
          {invoice && (
            <Badge className={getStatusColor(invoice.status)}>
              {getStatusLabel(invoice.status)}
            </Badge>
          )}
        </DialogTitle>
        <DialogDescription>
          {isEditing
            ? "Modifiez les informations de la facture"
            : "Créez une nouvelle facture pour votre client"}
        </DialogDescription>
      </DialogHeader>

      {/* --- CONTENU DU FORMULAIRE --- */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        {/* Informations générales */}
        <Card>
          <CardHeader>
            <CardTitle className="text-lg">Informations générales</CardTitle>
          </CardHeader>
          <CardContent className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <Label htmlFor="number">Numéro de facture</Label>
                <Input
                  id="number"
                  placeholder="Généré automatiquement si vide"
                  {...register("number")}
                />
              </div>
              <div>
                <Label htmlFor="currency">Devise</Label>
                <Select
                  value={watch("currency")}
                  onValueChange={(value) => setValue("currency", value)}
                >
                  <SelectTrigger>
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="EUR">EUR (€)</SelectItem>
                    <SelectItem value="USD">USD ($)</SelectItem>
                    <SelectItem value="FCFA">FCFA (F)</SelectItem>
                  </SelectContent>
                </Select>
              </div>
            </div>

            {/* Dates */}
            <div className="grid grid-cols-2 gap-4">
              <div>
                <Label>Date de facturation</Label>
                <Popover
                  open={isDatePickerOpen}
                  onOpenChange={setIsDatePickerOpen}
                >
                  <PopoverTrigger asChild>
                    <Button
                      variant="outline"
                      className={cn(
                        "w-full justify-start text-left font-normal",
                        !watchedDate && "text-muted-foreground"
                      )}
                    >
                      <CalendarIcon className="mr-2 h-4 w-4" />
                      {watchedDate
                        ? format(watchedDate, "dd MMM yyyy", { locale: fr })
                        : "Sélectionner une date"}
                    </Button>
                  </PopoverTrigger>
                  <PopoverContent className="w-auto p-0" align="start">
                    <Calendar
                      mode="single"
                      selected={watchedDate}
                      onSelect={(date) => {
                        if (date) {
                          setValue("date", date);
                          setIsDatePickerOpen(false);
                        }
                      }}
                      locale={fr}
                      initialFocus
                    />
                  </PopoverContent>
                </Popover>
              </div>
              <div>
                <Label>Date d'échéance</Label>
                <Popover
                  open={isDueDatePickerOpen}
                  onOpenChange={setIsDueDatePickerOpen}
                >
                  <PopoverTrigger asChild>
                    <Button
                      variant="outline"
                      className={cn(
                        "w-full justify-start text-left font-normal",
                        !watchedDueDate && "text-muted-foreground"
                      )}
                    >
                      <CalendarIcon className="mr-2 h-4 w-4" />
                      {watchedDueDate
                        ? format(watchedDueDate, "dd MMM yyyy", { locale: fr })
                        : "Optionnel"}
                    </Button>
                  </PopoverTrigger>
                  <PopoverContent className="w-auto p-0" align="start">
                    <Calendar
                      mode="single"
                      selected={watchedDueDate}
                      onSelect={(date) => {
                        setValue("dueDate", date);
                        setIsDueDatePickerOpen(false);
                      }}
                      locale={fr}
                      initialFocus
                    />
                  </PopoverContent>
                </Popover>
              </div>
            </div>

            {/* Statut */}
            <div>
              <Label htmlFor="status">Statut</Label>
              <Select
                value={watch("status")}
                onValueChange={(value) => setValue("status", value as any)}
              >
                <SelectTrigger>
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="draft">Brouillon</SelectItem>
                  <SelectItem value="sent">Envoyée</SelectItem>
                  <SelectItem value="paid">Payée</SelectItem>
                  <SelectItem value="overdue">En retard</SelectItem>
                </SelectContent>
              </Select>
            </div>
          </CardContent>
        </Card>

        {/* Informations client */}
        <Card>
          <CardHeader>
            <CardTitle className="text-lg">Informations client</CardTitle>
          </CardHeader>
          <CardContent className="space-y-4">
            <div>
              <Label htmlFor="clientName">Nom du client *</Label>
              <Input
                id="clientName"
                placeholder="Nom de l'entreprise ou du client"
                {...register("clientName", {
                  required: "Le nom du client est requis",
                })}
              />
              {errors.clientName && (
                <p className="text-sm text-red-500 mt-1">
                  {errors.clientName.message}
                </p>
              )}
            </div>
            <div>
              <Label htmlFor="clientEmail">Email du client</Label>
              <Input
                id="clientEmail"
                type="email"
                placeholder="client@exemple.com"
                {...register("clientEmail")}
              />
            </div>
            <div>
              <Label htmlFor="clientAddress">Adresse du client</Label>
              <Textarea
                id="clientAddress"
                placeholder="Adresse complète du client..."
                rows={3}
                {...register("clientAddress")}
              />
            </div>
          </CardContent>
        </Card>
      </div>

      {/* Articles */}
      <Card>
        <CardHeader className="flex flex-row items-center justify-between">
          <CardTitle className="text-lg">Articles & Services</CardTitle>
          <Button type="button" variant="outline" size="sm" onClick={addItem}>
            <Plus className="h-4 w-4 mr-2" />
            Ajouter un article
          </Button>
        </CardHeader>
        <CardContent>
          <div className="space-y-4">
            {fields.map((field, index) => (
              <Card key={field.id} className="p-4 border-dashed">
                <div className="grid grid-cols-1 md:grid-cols-12 gap-4 items-end">
                  <div className="md:col-span-5">
                    <Label>Description</Label>
                    <Input
                      placeholder="Description du service ou produit"
                      {...register(`items.${index}.description`, {
                        required: "La description est requise",
                      })}
                    />
                    {errors.items?.[index]?.description && (
                      <p className="text-sm text-red-500 mt-1">
                        {errors.items[index]?.description?.message}
                      </p>
                    )}
                  </div>
                  <div className="md:col-span-2">
                    <Label>Quantité</Label>
                    <Input
                      type="number"
                      min="0.01"
                      step="0.01"
                      placeholder="1"
                      {...register(`items.${index}.quantity`, {
                        required: "La quantité est requise",
                        min: {
                          value: 0.01,
                          message: "La quantité doit être positive",
                        },
                        valueAsNumber: true,
                      })}
                    />
                  </div>
                  <div className="md:col-span-3">
                    <Label>Prix unitaire</Label>
                    <Input
                      type="number"
                      min="0"
                      step="0.01"
                      placeholder="0.00"
                      {...register(`items.${index}.unitPrice`, {
                        required: "Le prix unitaire est requis",
                        min: {
                          value: 0,
                          message: "Le prix doit être positif",
                        },
                        valueAsNumber: true,
                      })}
                    />
                  </div>
                  <div className="md:col-span-1">
                    <Label className="text-sm text-gray-500">Total</Label>
                    <div className="text-sm font-medium mt-2">
                      {formatCurrency(
                        (watchedItems[index]?.quantity || 0) *
                          (watchedItems[index]?.unitPrice || 0),
                        watch("currency")
                      )}
                    </div>
                  </div>
                  <div className="md:col-span-1">
                    <Button
                      type="button"
                      variant="ghost"
                      size="sm"
                      onClick={() => removeItem(index)}
                      disabled={fields.length <= 1}
                      className="text-red-600 hover:text-red-700"
                    >
                      <Trash2 className="h-4 w-4" />
                    </Button>
                  </div>
                </div>
              </Card>
            ))}

            {/* Total */}
            <div className="flex justify-end">
              <Card className="w-auto">
                <CardContent className="pt-4">
                  <div className="text-right">
                    <div className="text-sm text-gray-500">Total général</div>
                    <div className="text-2xl font-bold text-blue-600">
                      {formatCurrency(total, watch("currency"))}
                    </div>
                  </div>
                </CardContent>
              </Card>
            </div>
          </div>
        </CardContent>
      </Card>

      {/* Notes */}
      <Card>
        <CardHeader>
          <CardTitle className="text-lg">Notes et commentaires</CardTitle>
        </CardHeader>
        <CardContent>
          <Textarea
            placeholder="Notes additionnelles, conditions de paiement, etc..."
            rows={4}
            {...register("notes")}
          />
        </CardContent>
      </Card>

      {/* Footer */}
      <DialogFooter className="flex justify-between">
        <div className="text-sm text-gray-500">
          Total:{" "}
          <strong>{formatCurrency(total, watch("currency"))}</strong>
        </div>
        <div className="flex space-x-2">
          <Button
            type="submit"
            disabled={
              !isValid || createMutation.isPending || updateMutation.isPending
            }
            className="flex items-center space-x-2"
          >
            <Save className="h-4 w-4" />
            <span>{isEditing ? "Mettre à jour" : "Créer la facture"}</span>
          </Button>
        </div>
      </DialogFooter>
    </form>
  );
};

export default InvoiceForm;
