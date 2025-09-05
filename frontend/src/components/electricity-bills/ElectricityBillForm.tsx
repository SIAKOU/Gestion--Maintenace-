import React, { useEffect } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import * as z from 'zod';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { format } from 'date-fns';
import { fr } from 'date-fns/locale';
import { CalendarIcon } from 'lucide-react';

import { cn } from '@/lib/utils';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import {
  Form,
  FormControl,
  FormField,
  FormItem,
  FormLabel,
  FormMessage,
} from '@/components/ui/form';
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select';
import { Textarea } from '@/components/ui/textarea';
import { Checkbox } from '@/components/ui/checkbox';
import { Popover, PopoverContent, PopoverTrigger } from '@/components/ui/popover';
import { Calendar } from '@/components/ui/calendar';
import { toast } from '@/hooks/use-toast';
import { api, ElectricityBill } from '@/lib/api';

interface ElectricityBillFormProps {
  onSuccess: () => void;
  bill?: ElectricityBill; // Optional, for editing
}

const formSchema = z.object({
  provider: z.string().min(1, { message: 'Le fournisseur est requis.' }),
  billDate: z.date({ required_error: 'La date de la facture est requise.' }),
  periodStart: z.date({ required_error: 'La date de début de période est requise.' }),
  periodEnd: z.date({ required_error: 'La date de fin de période est requise.' }),
  consumptionKwh: z.coerce.number().min(0, { message: 'La consommation doit être un nombre positif.' }),
  amount: z.coerce.number().min(0, { message: 'Le montant doit être un nombre positif.' }),
  isPaid: z.boolean().default(false),
  notes: z.string().optional(),
  // attachments: z.array(z.any()).optional(), // Skipping complex attachment handling for now
});

const ElectricityBillForm: React.FC<ElectricityBillFormProps> = ({ onSuccess, bill }) => {
  const queryClient = useQueryClient();

  const form = useForm<z.infer<typeof formSchema>>({
    resolver: zodResolver(formSchema),
    defaultValues: {
      provider: bill?.provider || '',
      billDate: bill?.billDate ? new Date(bill.billDate) : undefined,
      periodStart: bill?.periodStart ? new Date(bill.periodStart) : undefined,
      periodEnd: bill?.periodEnd ? new Date(bill.periodEnd) : undefined,
      consumptionKwh: bill?.consumptionKwh || 0,
      amount: bill?.amount || 0,
      isPaid: bill?.isPaid || false,
      notes: bill?.notes || '',
      // attachments: bill?.attachments || [],
    },
  });

  useEffect(() => {
    if (bill) {
      form.reset({
        provider: bill.provider,
        billDate: new Date(bill.billDate),
        periodStart: new Date(bill.periodStart),
        periodEnd: new Date(bill.periodEnd),
        consumptionKwh: bill.consumptionKwh,
        amount: bill.amount,
        isPaid: bill.isPaid,
        notes: bill.notes || '',
        // attachments: bill.attachments || [],
      });
    } else {
      form.reset({
        provider: '',
        billDate: undefined,
        periodStart: undefined,
        periodEnd: undefined,
        consumptionKwh: 0,
        amount: 0,
        isPaid: false,
        notes: '',
        // attachments: [],
      });
    }
  }, [bill, form]);

  const createUpdateMutation = useMutation({
    mutationFn: (data: z.infer<typeof formSchema>) => {
      const payload = {
        ...data,
        billDate: format(data.billDate, 'yyyy-MM-dd'),
        periodStart: format(data.periodStart, 'yyyy-MM-dd'),
        periodEnd: format(data.periodEnd, 'yyyy-MM-dd'),
      };
      if (bill) {
        return api.put(`electricity-bills/${bill.id}`, payload);
      } else {
        return api.post('electricity-bills', payload);
      }
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['electricityBills'] });
      toast({
        title: 'Succès',
        description: `Facture d'électricité ${bill ? 'mise à jour' : 'créée'} avec succès.`,
      });
      onSuccess();
    },
    onError: (err: any) => {
      toast({
        variant: 'destructive',
        title: 'Erreur',
        description: err.details?.error || `Impossible de ${bill ? 'mettre à jour' : 'créer'} la facture d'électricité.`,
      });
    },
  });

  const onSubmit = (data: z.infer<typeof formSchema>) => {
    createUpdateMutation.mutate(data);
  };

  return (
    <Form {...form}>
      <form onSubmit={form.handleSubmit(onSubmit)} className="space-y-4">
        <h2 className="text-2xl font-bold mb-4">{bill ? 'Modifier la facture d\'électricité' : 'Nouvelle facture d\'électricité'}</h2>

        <FormField
          control={form.control}
          name="provider"
          render={({ field }) => (
            <FormItem>
              <FormLabel>Fournisseur</FormLabel>
              <FormControl>
                <Input placeholder="Ex: Senelec" {...field} />
              </FormControl>
              <FormMessage />
            </FormItem>
          )}
        />

        <FormField
          control={form.control}
          name="billDate"
          render={({ field }) => (
            <FormItem className="flex flex-col">
              <FormLabel>Date de la facture</FormLabel>
              <Popover>
                <PopoverTrigger asChild>
                  <FormControl>
                    <Button
                      variant={'outline'}
                      className={cn(
                        'w-[240px] pl-3 text-left font-normal',
                        !field.value && 'text-muted-foreground'
                      )}
                    >
                      {field.value ? (
                        format(field.value, 'PPP', { locale: fr })
                      ) : (
                        <span>Choisir une date</span>
                      )}
                      <CalendarIcon className="ml-auto h-4 w-4 opacity-50" />
                    </Button>
                  </FormControl>
                </PopoverTrigger>
                <PopoverContent className="w-auto p-0" align="start">
                  <Calendar
                    mode="single"
                    selected={field.value}
                    onSelect={field.onChange}
                    disabled={(date) =>
                      date > new Date() || date < new Date('1900-01-01')
                    }
                    initialFocus
                    locale={fr}
                  />
                </PopoverContent>
              </Popover>
              <FormMessage />
            </FormItem>
          )}
        />

        <div className="grid grid-cols-2 gap-4">
          <FormField
            control={form.control}
            name="periodStart"
            render={({ field }) => (
              <FormItem className="flex flex-col">
                <FormLabel>Début de période</FormLabel>
                <Popover>
                  <PopoverTrigger asChild>
                    <FormControl>
                      <Button
                        variant={'outline'}
                        className={cn(
                          'w-full pl-3 text-left font-normal',
                          !field.value && 'text-muted-foreground'
                        )}
                      >
                        {field.value ? (
                          format(field.value, 'PPP', { locale: fr })
                        ) : (
                          <span>Choisir une date</span>
                        )}
                        <CalendarIcon className="ml-auto h-4 w-4 opacity-50" />
                      </Button>
                    </FormControl>
                  </PopoverTrigger>
                  <PopoverContent className="w-auto p-0" align="start">
                    <Calendar
                      mode="single"
                      selected={field.value}
                      onSelect={field.onChange}
                      disabled={(date) =>
                        date > new Date() || date < new Date('1900-01-01')
                      }
                      initialFocus
                      locale={fr}
                    />
                  </PopoverContent>
                </Popover>
                <FormMessage />
              </FormItem>
            )}
          />

          <FormField
            control={form.control}
            name="periodEnd"
            render={({ field }) => (
              <FormItem className="flex flex-col">
                <FormLabel>Fin de période</FormLabel>
                <Popover>
                  <PopoverTrigger asChild>
                    <FormControl>
                      <Button
                        variant={'outline'}
                        className={cn(
                          'w-full pl-3 text-left font-normal',
                          !field.value && 'text-muted-foreground'
                        )}
                      >
                        {field.value ? (
                          format(field.value, 'PPP', { locale: fr })
                        ) : (
                          <span>Choisir une date</span>
                        )}
                        <CalendarIcon className="ml-auto h-4 w-4 opacity-50" />
                      </Button>
                    </FormControl>
                  </PopoverTrigger>
                  <PopoverContent className="w-auto p-0" align="start">
                    <Calendar
                      mode="single"
                      selected={field.value}
                      onSelect={field.onChange}
                      disabled={(date) =>
                        date > new Date() || date < new Date('1900-01-01')
                      }
                      initialFocus
                      locale={fr}
                    />
                  </PopoverContent>
                </Popover>
                <FormMessage />
              </FormItem>
            )}
          />
        </div>

        <FormField
          control={form.control}
          name="consumptionKwh"
          render={({ field }) => (
            <FormItem>
              <FormLabel>Consommation (kWh)</FormLabel>
              <FormControl>
                <Input type="number" placeholder="Ex: 150" {...field} onChange={e => field.onChange(parseFloat(e.target.value))} />
              </FormControl>
              <FormMessage />
            </FormItem>
          )}
        />

        <FormField
          control={form.control}
          name="amount"
          render={({ field }) => (
            <FormItem>
              <FormLabel>Montant (FCFA)</FormLabel>
              <FormControl>
                <Input type="number" placeholder="Ex: 15000" {...field} onChange={e => field.onChange(parseFloat(e.target.value))} />
              </FormControl>
              <FormMessage />
            </FormItem>
          )}
        />

        <FormField
          control={form.control}
          name="isPaid"
          render={({ field }) => (
            <FormItem className="flex flex-row items-start space-x-3 space-y-0 rounded-md border p-4">
              <FormControl>
                <Checkbox
                  checked={field.value}
                  onCheckedChange={field.onChange}
                />
              </FormControl>
              <div className="space-y-1 leading-none">
                <FormLabel>
                  Payée
                </FormLabel>
              </div>
              <FormMessage />
            </FormItem>
          )}
        />

        <FormField
          control={form.control}
          name="notes"
          render={({ field }) => (
            <FormItem>
              <FormLabel>Notes</FormLabel>
              <FormControl>
                <Textarea placeholder="Ajouter des notes ici..." {...field} />
              </FormControl>
              <FormMessage />
            </FormItem>
          )}
        />

        <Button type="submit" disabled={createUpdateMutation.isPending}>
          {createUpdateMutation.isPending ? 'Enregistrement...' : (bill ? 'Mettre à jour' : 'Créer')}
        </Button>
      </form>
    </Form>
  );
};

export default ElectricityBillForm;