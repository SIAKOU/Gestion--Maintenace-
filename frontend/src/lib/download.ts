import jsPDF from 'jspdf';
import 'jspdf-autotable';
import { Invoice } from './api';
import { Document, Packer, Paragraph, TextRun } from 'docx';
import { saveAs } from 'file-saver';

export const downloadInvoicePdf = (invoice: Invoice) => {
  const doc = new jsPDF();

  doc.text(`Facture #${invoice.number}`, 14, 20);
  doc.text(`Date: ${invoice.date}`, 14, 30);
  doc.text(`Client: ${invoice.clientName}`, 14, 40);

  const tableColumn = ["Description", "Quantité", "Prix Unitaire", "Total"];
  const tableRows = [];

  invoice.items.forEach(item => {
    const itemData = [
      item.description,
      item.quantity,
      `${item.unitPrice} ${invoice.currency}`,
      `${item.quantity * item.unitPrice} ${invoice.currency}`
    ];
    tableRows.push(itemData);
  });

  (doc as any).autoTable({
    head: [tableColumn],
    body: tableRows,
    startY: 50,
  });

  doc.text(`Total: ${invoice.total} ${invoice.currency}`, 14, (doc as any).autoTable.previous.finalY + 10);

  doc.save(`facture-${invoice.number}.pdf`);
};

export const downloadInvoiceDocx = (invoice: Invoice) => {
  const doc = new Document({
    sections: [{
      children: [
        new Paragraph({
          children: [
            new TextRun({
              text: `Facture #${invoice.number}`,
              bold: true,
              size: 28,
            }),
          ],
        }),
        new Paragraph({
          children: [
            new TextRun({
              text: `Date: ${invoice.date}`,
            }),
          ],
        }),
        new Paragraph({
          children: [
            new TextRun({
              text: `Client: ${invoice.clientName}`,
            }),
          ],
        }),
        new Paragraph({
          children: [
            new TextRun({
              text: " ",
            }),
          ],
        }),
        ...invoice.items.flatMap(item => [
          new Paragraph({
            children: [
              new TextRun({
                text: `${item.description} - ${item.quantity} x ${item.unitPrice} ${invoice.currency}`,
              }),
            ],
          }),
        ]),
        new Paragraph({
          children: [
            new TextRun({
              text: " ",
            }),
          ],
        }),
        new Paragraph({
          children: [
            new TextRun({
              text: `Total: ${invoice.total} ${invoice.currency}`,
              bold: true,
            }),
          ],
        }),
      ],
    }],
  });

  Packer.toBlob(doc).then(blob => {
    saveAs(blob, `facture-${invoice.number}.docx`);
  });
};
