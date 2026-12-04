"""Minimaler .docx-Erzeuger ohne Zusatzpakete (nur Python-Standardbibliothek).
Kann: Titel, Überschriften, Absätze mit **fett**, Aufzählungen, Tabellen (Kopfzeile farbig), Links als Text.
Gebraucht für Recherche-Dokumente (z. B. docs/Recherche-Kameras-*.docx), wenn kein Word/python-docx da ist.
Aufruf als Modul: from docx_einfach import Doc; d = Doc(); d.h1('…'); d.p('…'); d.save('x.docx')"""
import re
import zipfile
from xml.sax.saxutils import escape

BLAU = '0071BC'
GRUEN = '8DC63F'


def _runs(text, size=None, color=None):
    """**fett** in Runs zerlegen."""
    out = []
    for i, teil in enumerate(re.split(r'\*\*', text)):
        if not teil:
            continue
        rpr = ''
        if i % 2:
            rpr += '<w:b/>'
        if color:
            rpr += f'<w:color w:val="{color}"/>'
        if size:
            rpr += f'<w:sz w:val="{size}"/><w:szCs w:val="{size}"/>'
        out.append(f'<w:r>{"<w:rPr>" + rpr + "</w:rPr>" if rpr else ""}<w:t xml:space="preserve">{escape(teil)}</w:t></w:r>')
    return ''.join(out)


class Doc:
    def __init__(self):
        self.body = []

    def _p(self, text, size=None, color=None, before=0, after=120, shade=None, indent=None):
        ppr = f'<w:spacing w:before="{before}" w:after="{after}"/>'
        if shade:
            ppr += f'<w:shd w:val="clear" w:color="auto" w:fill="{shade}"/>'
        if indent:
            ppr += f'<w:ind w:left="{indent}" w:hanging="240"/>'
        self.body.append(f'<w:p><w:pPr>{ppr}</w:pPr>{_runs(text, size, color)}</w:p>')

    def title(self, text):
        self._p('**' + text + '**', size=36, color=BLAU, after=80)

    def h1(self, text):
        self._p('**' + text + '**', size=28, color=BLAU, before=280, after=100)

    def h2(self, text):
        self._p('**' + text + '**', size=24, color='0E2A3F', before=200, after=80)

    def p(self, text, size=21):
        self._p(text, size=size)

    def note(self, text):
        self._p(text, size=20, shade='EEF4F8', after=160)

    def bullets(self, items, size=21):
        for it in items:
            self._p('• ' + it, size=size, after=60, indent=360)

    def table(self, kopf, zeilen, breiten=None):
        n = len(kopf)
        breiten = breiten or [int(9600 / n)] * n
        grid = ''.join(f'<w:gridCol w:w="{b}"/>' for b in breiten)
        rand = ''.join(f'<w:{s} w:val="single" w:sz="4" w:space="0" w:color="C8D3DC"/>' for s in ('top', 'left', 'bottom', 'right', 'insideH', 'insideV'))

        def zelle(text, b, kopfzeile):
            fill = f'<w:shd w:val="clear" w:color="auto" w:fill="{BLAU}"/>' if kopfzeile else ''
            absaetze = ''.join(
                f'<w:p><w:pPr><w:spacing w:before="0" w:after="40"/></w:pPr>{_runs(("**" + z + "**") if kopfzeile else z, 18, "FFFFFF" if kopfzeile else None)}</w:p>'
                for z in str(text).split('\n'))
            return f'<w:tc><w:tcPr><w:tcW w:w="{b}" w:type="dxa"/>{fill}</w:tcPr>{absaetze}</w:tc>'

        rows = '<w:tr><w:trPr><w:tblHeader/></w:trPr>' + ''.join(zelle(k, b, True) for k, b in zip(kopf, breiten)) + '</w:tr>'
        for z in zeilen:
            rows += '<w:tr><w:trPr><w:cantSplit/></w:trPr>' + ''.join(zelle(c, b, False) for c, b in zip(z, breiten)) + '</w:tr>'
        self.body.append(f'<w:tbl><w:tblPr><w:tblW w:w="{sum(breiten)}" w:type="dxa"/><w:tblBorders>{rand}</w:tblBorders>'
                         f'<w:tblCellMar><w:left w:w="80" w:type="dxa"/><w:right w:w="80" w:type="dxa"/></w:tblCellMar></w:tblPr>'
                         f'<w:tblGrid>{grid}</w:tblGrid>{rows}</w:tbl>')
        self._p('', after=60)

    def save(self, pfad):
        doc = ('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
               '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>'
               + ''.join(self.body) +
               '<w:sectPr><w:pgSz w:w="16838" w:h="11906" w:orient="landscape"/>'
               '<w:pgMar w:top="900" w:right="900" w:bottom="900" w:left="900" w:header="400" w:footer="400" w:gutter="0"/></w:sectPr>'
               '</w:body></w:document>')
        styles = ('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
                  '<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:docDefaults><w:rPrDefault><w:rPr>'
                  '<w:rFonts w:ascii="Calibri" w:hAnsi="Calibri" w:eastAsia="Calibri" w:cs="Calibri"/><w:sz w:val="21"/><w:lang w:val="ru-RU"/>'
                  '</w:rPr></w:rPrDefault></w:docDefaults></w:styles>')
        types = ('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
                 '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
                 '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
                 '<Default Extension="xml" ContentType="application/xml"/>'
                 '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
                 '<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>'
                 '</Types>')
        rels = ('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
                '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
                '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
                '</Relationships>')
        drels = ('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
                 '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
                 '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
                 '</Relationships>')
        with zipfile.ZipFile(pfad, 'w', zipfile.ZIP_DEFLATED) as z:
            z.writestr('[Content_Types].xml', types)
            z.writestr('_rels/.rels', rels)
            z.writestr('word/document.xml', doc)
            z.writestr('word/styles.xml', styles)
            z.writestr('word/_rels/document.xml.rels', drels)
