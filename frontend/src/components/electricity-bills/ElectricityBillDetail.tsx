import React from 'react';
import { format, parseISO } from 'date-fns';
import { fr } from 'date-fns/locale';

import { ElectricityBill } from '@/lib/api';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';

interface ElectricityBillDetailProps {
  bill: ElectricityBill;
  onClose: () => void;
}

const ElectricityBillDetail: React.FC<ElectricityBillDetailProps> = ({ bill, onClose }) => {
  const formatDate = (dateString: string) => {
    try {
      return format(parseISO(dateString), 'dd MMMM yyyy', { locale: fr });
    } catch {
      return dateString;
    }
  };

  return (
    <Card className="w-full">
      <CardHeader>
        <CardTitle>Détails de la facture d'électricité</CardTitle>
      </CardHeader>
      <CardContent className="space-y-4">
        <div>
          <p className="text-sm font-medium">Fournisseur:</p>
          <p className="text-lg">{bill.provider}</p>
        </div>
        <div>
          <p className="text-sm font-medium">Date de la facture:</p>
          <p className="text-lg">{formatDate(bill.billDate)}</p>
        </div>
        <div>
          <p className="text-sm font-medium">Période de consommation:</p>
          <p className="text-lg">{formatDate(bill.periodStart)} - {formatDate(bill.periodEnd)}</p>
        </div>
        <div>
          <p className="text-sm font-medium">Consommation (kWh):</p>
          <p className="text-lg">{bill.consumptionKwh}</p>
        </div>
        <div>
          <p className="text-sm font-medium">Montant:</p>
          <p className="text-lg">{bill.amount} FCFA</p>
        </div>
        <div>
          <p className="text-sm font-medium">Statut:</p>
          <Badge variant={bill.isPaid ? "default" : "secondary"}>{bill.isPaid ? "Payée" : "Non payée"}</Badge>
        </div>
        {bill.notes && (
          <div>
            <p className="text-sm font-medium">Notes:</p>
            <p className="text-lg">{bill.notes}</p>
          </div>
        )}
        {/* Attachments display can be added here if needed */}
        <Button onClick={onClose} className="mt-4">Fermer</Button>
      </CardContent>
    </Card>
  );
};

export default ElectricityBillDetail;