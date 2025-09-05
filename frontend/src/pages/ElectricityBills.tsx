import React, { useState } from "react";
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { AlertTriangle, Plus, Search, Filter, FileText, Eye, Edit, Trash2 } from "lucide-react";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Badge } from "@/components/ui/badge";
import { Dialog, DialogContent, DialogTrigger } from "@/components/ui/dialog";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { Skeleton } from "@/components/ui/skeleton";
import { Alert, AlertDescription, AlertTitle } from "@/components/ui/alert";
import { DropdownMenu, DropdownMenuContent, DropdownMenuItem, DropdownMenuTrigger } from "@/components/ui/dropdown-menu";
import { useDebounce } from "@/hooks/useDebounce";
import { api, ElectricityBill } from "@/lib/api";
import { toast } from "@/hooks/use-toast";
import { format, parseISO } from "date-fns";
import { fr } from "date-fns/locale";
import ElectricityBillForm from "@/components/electricity-bills/ElectricityBillForm";
import ElectricityBillDetail from "@/components/electricity-bills/ElectricityBillDetail";




type ElectricityBillsResponse = {
  electricityBills: ElectricityBill[];
};

const ElectricityBills = () => {
  const [searchTerm, setSearchTerm] = useState("");
  const debouncedSearchTerm = useDebounce(searchTerm, 500);
  const [filterStatus, setFilterStatus] = useState("all");
  const [isCreateModalOpen, setIsCreateModalOpen] = useState(false);
  const [isDetailModalOpen, setIsDetailModalOpen] = useState(false);
  const [isEditModalOpen, setIsEditModalOpen] = useState(false);
  const [selectedBill, setSelectedBill] = useState<ElectricityBill | null>(null);

  const queryClient = useQueryClient();

  const { data, isLoading, error } = useQuery<ElectricityBillsResponse>({
    queryKey: ["electricityBills", filterStatus, debouncedSearchTerm],
    queryFn: () => {
      const params = new URLSearchParams();
      if (filterStatus !== "all") params.append("isPaid", filterStatus);
      if (debouncedSearchTerm) params.append("search", debouncedSearchTerm);
      return api.get(`electricity-bills?${params.toString()}`);
    },
  });

  const deleteMutation = useMutation({
    mutationFn: (id: string) => api.delete(`electricity-bills/${id}`),
    onSuccess: () => {
      toast({ title: "Succès", description: "La facture d'électricité a été supprimée." });
      queryClient.invalidateQueries({ queryKey: ["electricityBills"] });
    },
    onError: (err: any) => {
      toast({ variant: "destructive", title: "Erreur", description: err.details?.error || "Impossible de supprimer la facture." });
    },
  });

  const electricityBills = data?.electricityBills || [];

  const handleShowDetails = (bill: ElectricityBill) => {
    setSelectedBill(bill);
    setIsDetailModalOpen(true);
  };

  const handleEditBill = (bill: ElectricityBill) => {
    setSelectedBill(bill);
    setIsEditModalOpen(true);
  };

  const handleDeleteBill = (bill: ElectricityBill) => {
    if (confirm(`Êtes-vous sûr de vouloir supprimer la facture de ${bill.provider} du ${bill.billDate} ?`)) {
      deleteMutation.mutate(bill.id);
    }
  };
  
  const handleDownloadPdf = (bill: ElectricityBill) => {
    window.open(`${api.defaults.baseURL}/electricity-bills/${bill.id}/download-receipt`, '_blank');
  };
  
  const formatDate = (dateString: string) => {
    try {
      return format(parseISO(dateString), "dd MMM yyyy", { locale: fr });
    } catch {
      return dateString;
    }
  };

  if (error) {
    return (
      <Alert className="max-w-2xl mx-auto">
        <AlertTriangle className="h-4 w-4" />
        <AlertTitle>Erreur</AlertTitle>
        <AlertDescription>
          Impossible de charger les factures d'électricité. Veuillez réessayer.
        </AlertDescription>
      </Alert>
    );
  }

  return (
    <div className="space-y-6">
      <div className="flex justify-between items-center">
        <h1 className="text-3xl font-bold">Factures d'électricité</h1>
        <div className="flex gap-2">
          <Dialog open={isCreateModalOpen} onOpenChange={setIsCreateModalOpen}>
            <DialogTrigger asChild>
              <Button><Plus className="mr-2 h-4 w-4" /> Nouvelle facture</Button>
            </DialogTrigger>
            <DialogContent>
              <ElectricityBillForm onSuccess={() => { setIsCreateModalOpen(false); queryClient.invalidateQueries({ queryKey: ["electricityBills"] }); }} />
            </DialogContent>
          </Dialog>
          <Button variant="outline" onClick={() => window.open(`${api.defaults.baseURL}/electricity-bills/download`, '_blank')}>
            <FileText className="mr-2 h-4 w-4" /> Télécharger en CSV
          </Button>
        </div>
      </div>

      <Card>
        <CardContent className="pt-6">
          <div className="flex gap-4">
            <Input
              placeholder="Rechercher par fournisseur..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
            <Select value={filterStatus} onValueChange={setFilterStatus}>
              <SelectTrigger className="w-48">
                <SelectValue placeholder="Filtrer par statut" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">Tous</SelectItem>
                <SelectItem value="true">Payée</SelectItem>
                <SelectItem value="false">Non payée</SelectItem>
              </SelectContent>
            </Select>
          </div>
        </CardContent>
      </Card>

      <Card>
        <CardHeader>
          <CardTitle>{electricityBills.length} Facture(s)</CardTitle>
        </CardHeader>
        <CardContent>
          {isLoading ? (
            <Skeleton className="h-48" />
          ) : (
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Fournisseur</TableHead>
                  <TableHead>Date</TableHead>
                  <TableHead>Période</TableHead>
                  <TableHead>Consommation (kWh)</TableHead>
                  <TableHead>Montant</TableHead>
                  <TableHead>Statut</TableHead>
                  <TableHead>Actions</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {electricityBills.map((bill) => (
                  <TableRow key={bill.id}>
                    <TableCell>{bill.provider}</TableCell>
                    <TableCell>{formatDate(bill.billDate)}</TableCell>
                    <TableCell>{formatDate(bill.periodStart)} - {formatDate(bill.periodEnd)}</TableCell>
                    <TableCell>{bill.consumptionKwh}</TableCell>
                    <TableCell>{bill.amount} FCFA</TableCell>
                    <TableCell><Badge variant={bill.isPaid ? "default" : "secondary"}>{bill.isPaid ? "Payée" : "Non payée"}</Badge></TableCell>
                    <TableCell>
                      <DropdownMenu>
                        <DropdownMenuTrigger asChild>
                          <Button variant="ghost" size="sm">Actions</Button>
                        </DropdownMenuTrigger>
                        <DropdownMenuContent>
                          <DropdownMenuItem onClick={() => handleShowDetails(bill)}>Voir</DropdownMenuItem>
                          <DropdownMenuItem onClick={() => handleEditBill(bill)}>Modifier</DropdownMenuItem>
                          <DropdownMenuItem onClick={() => handleDownloadPdf(bill)}>Télécharger en PDF</DropdownMenuItem>
                          <DropdownMenuItem onClick={() => handleDeleteBill(bill)} className="text-red-500">Supprimer</DropdownMenuItem>
                        </DropdownMenuContent>
                      </DropdownMenu>
                    </TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          )}
        </CardContent>
      </Card>

      <Dialog open={isDetailModalOpen} onOpenChange={setIsDetailModalOpen}>
        <DialogContent>
          {selectedBill && <ElectricityBillDetail bill={selectedBill} onClose={() => setIsDetailModalOpen(false)} />}
        </DialogContent>
      </Dialog>

      <Dialog open={isEditModalOpen} onOpenChange={setIsEditModalOpen}>
        <DialogContent>
          {selectedBill && <ElectricityBillForm bill={selectedBill} onSuccess={() => { setIsEditModalOpen(false); queryClient.invalidateQueries({ queryKey: ["electricityBills"] }); }} />}
        </DialogContent>
      </Dialog>

    </div>
  );
};

export default ElectricityBills;
