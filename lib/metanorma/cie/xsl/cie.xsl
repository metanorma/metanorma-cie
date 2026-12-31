<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
	xmlns:fo="http://www.w3.org/1999/XSL/Format"
	xmlns:mn="https://www.metanorma.org/ns/standoc"
	xmlns:mnx="https://www.metanorma.org/ns/xslt"
	xmlns:mathml="http://www.w3.org/1998/Math/MathML"
	xmlns:xalan="http://xml.apache.org/xalan"
	xmlns:fox="http://xmlgraphics.apache.org/fop/extensions"
	xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf"
	xmlns:xlink="http://www.w3.org/1999/xlink"
	xmlns:java="http://xml.apache.org/xalan/java"
	exclude-result-prefixes="java"
	version="1.0">

	<!-- CIE taste: the cover page CIE prints on its Technical Notes and
	     Technical Reports. mn2pdf merges this stylesheet over the ISO
	     international-standard stylesheet by mn2pdf's xsl-file-override
	     option: the templates below replace the ISO cover page, and the
	     ISO body layout, running heads and footers are left untouched. -->

	<xsl:template name="layout-master-set">
		<fo:layout-master-set>
			<fo:simple-page-master master-name="cie-cover" page-width="210mm" page-height="297mm" margin="0mm">
				<fo:region-body margin="0mm"/>
			</fo:simple-page-master>
		</fo:layout-master-set>
	</xsl:template>

	<xsl:template name="cover-page">
		<xsl:param name="num"/>
		<xsl:variable name="contextNode" select="xalan:evaluate($bibdataContextNode)"/>
		<xsl:variable name="publisher" select="$contextNode/mn:contributor[mn:role/@type = 'publisher']/mn:organization"/>
		<xsl:variable name="doi" select="normalize-space($contextNode/mn:uri[@type = 'doi'])"/>
		<xsl:variable name="isbn" select="normalize-space($contextNode/mn:docidentifier[@type = 'ISBN'][1])"/>
		<xsl:variable name="primary_id" select="$contextNode/mn:docidentifier[@primary = 'true']"/>
		<xsl:variable name="doctype_label">
			<xsl:choose>
				<xsl:when test="$contextNode/mn:ext/mn:doctype[@language = $lang]">
					<xsl:value-of select="$contextNode/mn:ext/mn:doctype[@language = $lang]"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="$contextNode/mn:ext/mn:doctype[not(@language) or @language = '']"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<fo:page-sequence master-reference="cie-cover" force-page-count="no-force" initial-page-number="1">
			<fo:flow flow-name="xsl-region-body">
				<xsl:call-template name="insert_firstpage_id">
					<xsl:with-param name="num" select="$num"/>
				</xsl:call-template>

				<!-- CIE logo, top left (25mm/23mm): the wordmark, with the
				     commission's name in the three working languages under it. -->
				<fo:block-container absolute-position="absolute" left="25mm" top="23mm" width="73mm">
					<fo:block font-size="0pt" role="SKIP">
						<xsl:choose>
							<xsl:when test="$publisher/mn:logo/mn:image/*[local-name() = 'svg']">
								<fo:instream-foreign-object content-width="42.7mm" fox:alt-text="International Commission on Illumination" fox:placement="Block">
									<xsl:copy-of select="$publisher/mn:logo/mn:image/*[local-name() = 'svg']"/>
								</fo:instream-foreign-object>
							</xsl:when>
							<xsl:when test="$publisher/mn:logo/mn:image/@src">
								<fo:external-graphic src="url({$publisher/mn:logo/mn:image/@src})" content-width="42.7mm" fox:alt-text="International Commission on Illumination" fox:placement="Block"/>
							</xsl:when>
							<xsl:otherwise>
								<fo:block font-family="Carlito, Calibri, Arial, sans-serif" font-size="26pt" font-weight="bold" color="#1857A8">cie</fo:block>
							</xsl:otherwise>
						</xsl:choose>
					</fo:block>
					<fo:block font-family="Arial, Helvetica, sans-serif" font-size="10pt" line-height="1.18" color="#666666" margin-top="13pt">
						<fo:block>International Commission on Illumination</fo:block>
						<fo:block>Commission Internationale de l'Eclairage</fo:block>
						<fo:block>Internationale Beleuchtungskommission</fo:block>
					</fo:block>
				</fo:block-container>

				<!-- ISBN and DOI, top right, right-aligned -->
				<fo:block-container absolute-position="absolute" left="91mm" top="25mm" width="94mm">
					<fo:block font-family="Arial, Helvetica, sans-serif" font-size="10pt" line-height="1.35" text-align="right">
						<xsl:if test="$isbn != ''">
							<fo:block>ISBN <xsl:value-of select="$isbn"/></fo:block>
						</xsl:if>
						<xsl:if test="$doi != ''">
							<fo:block>DOI: <xsl:value-of select="$doi"/></fo:block>
						</xsl:if>
					</fo:block>
				</fo:block-container>

				<!-- Document type, large grey two-line label -->
				<fo:block-container absolute-position="absolute" left="25mm" top="108mm" width="160mm">
					<fo:block font-family="Arial, Helvetica, sans-serif" font-weight="bold" line-height="1.03" color="#404040" text-transform="uppercase" letter-spacing="0.2pt">
						<xsl:attribute name="font-size">
							<xsl:choose>
								<xsl:when test="string-length(normalize-space($doctype_label)) &gt; 18">44pt</xsl:when>
								<xsl:when test="string-length(normalize-space($doctype_label)) &gt; 14">56pt</xsl:when>
								<xsl:otherwise>72pt</xsl:otherwise>
							</xsl:choose>
						</xsl:attribute>
						<xsl:value-of select="normalize-space($doctype_label)"/>
					</fo:block>
				</fo:block-container>

				<!-- Title -->
				<fo:block-container absolute-position="absolute" left="25mm" top="196mm" width="160mm">
					<fo:block font-family="Arial, Helvetica, sans-serif" font-size="24pt" font-weight="bold" line-height="1.15" color="#000000">
						<xsl:apply-templates select="$contextNode/mn:title[@language = $lang and @type = 'title-intro']"/>
						<xsl:apply-templates select="$contextNode/mn:title[@language = $lang and @type = 'title-main']"/>
						<xsl:apply-templates select="$contextNode/mn:title[@language = $lang and @type = 'title-part']"/>
						<xsl:apply-templates select="$contextNode/mn:title[@language = $lang and @type = 'title-complementary']"/>
					</fo:block>
				</fo:block-container>

				<!-- Identifier, at the foot, above a rule across the text column -->
				<fo:block-container absolute-position="absolute" left="25mm" top="262mm" width="160mm">
					<fo:block font-family="Arial, Helvetica, sans-serif" font-size="12pt" font-weight="bold" color="#000000">
						<xsl:choose>
							<xsl:when test="$primary_id">
								<xsl:value-of select="normalize-space($primary_id)"/>
							</xsl:when>
							<xsl:otherwise>
								<xsl:value-of select="normalize-space($contextNode/mn:docidentifier[1])"/>
							</xsl:otherwise>
						</xsl:choose>
					</fo:block>
					<fo:block border-top="0.5pt solid #000000" margin-top="3.5mm" font-size="0pt" role="SKIP">&#160;</fo:block>
				</fo:block-container>

			</fo:flow>
		</fo:page-sequence>
	</xsl:template>


	<!-- The ISO inner cover page renders the copyright statement in a
	     fixed-height container aligned to the page foot, so a statement
	     longer than the box is clipped. CIE prints its organisation page
	     in full flow at the inside front cover: render the boilerplate
	     statement as an ordinary flowing page, keeping the ISO preface
	     page numbering, running head and footer. -->
	<xsl:template name="inner-cover-page">
		<xsl:param name="num"/>
		<xsl:if test="normalize-space(/mn:metanorma/mn:boilerplate/mn:copyright-statement) != ''">
			<fo:page-sequence force-page-count="no-force" xsl:use-attribute-sets="page-sequence-preface">
				<xsl:call-template name="refinePageSequenceCommon"/>
				<xsl:call-template name="refine_page-sequence-preface"/>
				<xsl:variable name="document-master-reference_addon" select="$variables/mnx:doc[@num = $num]/document-master-reference_addon"/>
				<xsl:attribute name="master-reference">
					<xsl:value-of select="concat('preface_first',$document-master-reference_addon)"/>
				</xsl:attribute>
				<xsl:call-template name="insertHeaderEven">
					<xsl:with-param name="num" select="$num"/>
					<xsl:with-param name="header_region_name"><xsl:value-of select="concat('header-preface-first',$document-master-reference_addon)"/></xsl:with-param>
				</xsl:call-template>
				<xsl:call-template name="insertHeaderFooter">
					<xsl:with-param name="num" select="$num"/>
					<xsl:with-param name="font-weight">normal</xsl:with-param>
					<xsl:with-param name="is_footer">true</xsl:with-param>
					<xsl:with-param name="insert_header_first">false</xsl:with-param>
				</xsl:call-template>
				<fo:flow flow-name="xsl-region-body" role="SKIP">
					<xsl:apply-templates select="/mn:metanorma/mn:boilerplate/mn:copyright-statement"/>
				</fo:flow>
			</fo:page-sequence>
		</xsl:if>
	</xsl:template>

	<!-- CIE typography runs through the document: Arial 10pt body,
	     Arial Bold headings, Arial Bold running heads, Arial footer. -->
	<xsl:attribute-set name="root-style">
		<xsl:attribute name="font-family">Arial, Helvetica, sans-serif</xsl:attribute>
		<xsl:attribute name="font-family-generic">Sans</xsl:attribute>
		<xsl:attribute name="font-size">10pt</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="xref-style">
		<xsl:attribute name="color">black</xsl:attribute>
		<xsl:attribute name="text-decoration">none</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="p-style">
		<xsl:attribute name="text-align">justify</xsl:attribute>
		<xsl:attribute name="margin-bottom">10pt</xsl:attribute>
		<xsl:attribute name="line-height">1.15</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="title-style">
		<xsl:attribute name="font-size">11pt</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
		<xsl:attribute name="space-after">8pt</xsl:attribute>
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_title-style">
		<xsl:param name="element-name"/>
		<xsl:variable name="level">
			<xsl:call-template name="getLevel"/>
		</xsl:variable>
		<xsl:choose>
			<xsl:when test="$level = 1">
				<xsl:attribute name="font-size">11pt</xsl:attribute>
				<xsl:attribute name="space-before">10pt</xsl:attribute>
				<xsl:attribute name="space-after">8pt</xsl:attribute>
			</xsl:when>
			<xsl:otherwise>
				<xsl:attribute name="font-size">10pt</xsl:attribute>
				<xsl:attribute name="space-before">8pt</xsl:attribute>
				<xsl:attribute name="space-after">4pt</xsl:attribute>
			</xsl:otherwise>
		</xsl:choose>
		<xsl:if test="parent::mn:references[not(@normative='true')]">
			<xsl:variable name="bibliography_title_styles">
				<styles xsl:use-attribute-sets="bibliography-title-style"><xsl:call-template name="refine_bibliography-title-style"/></styles>
			</xsl:variable>
			<xsl:copy-of select="xalan:nodeset($bibliography_title_styles)/styles/@*"/>
		</xsl:if>
		<xsl:attribute name="role">H<xsl:value-of select="$level"/></xsl:attribute>
	</xsl:template>

	<!-- CIE page margins: 24.5mm on both sides, matching the 161mm
	     column of the source publications. -->
	<xsl:variable name="marginLeftRight1">24.5</xsl:variable>
	<xsl:variable name="marginLeftRight2">24.5</xsl:variable>
	<xsl:variable name="marginTop">24.5</xsl:variable>
	<xsl:variable name="marginBottom">16</xsl:variable>

	<!-- Running heads: the CIE identifier, Arial Bold 10pt, without the
	     ISO trailing colon that the ISO ISOnumber suffix adds. -->
	<xsl:template name="insertHeaderEvenISO">
		<xsl:param name="num"/>
		<xsl:param name="is_header">true</xsl:param>
		<xsl:param name="border_around_page">false</xsl:param>
		<xsl:param name="header_region_name">header-even</xsl:param>
		<xsl:variable name="contextNode" select="xalan:evaluate($bibdataContextNode)"/>
		<xsl:variable name="cie_id" select="normalize-space($contextNode/mn:docidentifier[@primary = 'true'])"/>
		<fo:static-content flow-name="{$header_region_name}" role="artifact">
			<fo:block-container height="24mm" display-align="before" role="SKIP">
				<fo:block font-family="Arial, Helvetica, sans-serif" font-size="10pt" font-weight="bold" padding-top="12.5mm" line-height="1.1" text-align="left">
					<xsl:if test="$is_header = 'true'"><xsl:value-of select="$cie_id"/></xsl:if>
				</fo:block>
			</fo:block-container>
		</fo:static-content>
	</xsl:template>

	<xsl:template name="insertHeaderOddISO">
		<xsl:param name="num"/>
		<xsl:param name="is_header">true</xsl:param>
		<xsl:param name="border_around_page">false</xsl:param>
		<xsl:variable name="contextNode" select="xalan:evaluate($bibdataContextNode)"/>
		<xsl:variable name="cie_id" select="normalize-space($contextNode/mn:docidentifier[@primary = 'true'])"/>
		<fo:static-content flow-name="header-odd" role="artifact">
			<fo:block-container height="24mm" display-align="before" role="SKIP">
				<fo:block font-family="Arial, Helvetica, sans-serif" font-size="10pt" font-weight="bold" padding-top="12.5mm" line-height="1.1" text-align="right">
					<xsl:if test="$is_header = 'true'"><xsl:value-of select="$cie_id"/></xsl:if>
				</fo:block>
			</fo:block-container>
		</fo:static-content>
	</xsl:template>

	<xsl:template name="insertHeaderFirstISO">
		<xsl:param name="num"/>
		<xsl:variable name="contextNode" select="xalan:evaluate($bibdataContextNode)"/>
		<xsl:variable name="cie_id" select="normalize-space($contextNode/mn:docidentifier[@primary = 'true'])"/>
		<fo:static-content flow-name="header-first" role="artifact">
			<fo:block-container height="24mm" display-align="before" role="SKIP">
				<fo:block font-family="Arial, Helvetica, sans-serif" font-size="10pt" font-weight="bold" padding-top="12.5mm" line-height="1.1" text-align="right">
					<xsl:value-of select="$cie_id"/>
				</fo:block>
			</fo:block-container>
		</fo:static-content>
	</xsl:template>

	<!-- Footers: page number on the outer edge, copyright on the inner. -->
	<xsl:template name="insertFooterEvenISO">
		<xsl:param name="num"/>
		<xsl:param name="font-weight" select="'bold'"/>
		<xsl:param name="insert_footer_last">true</xsl:param>
		<fo:static-content flow-name="footer-even" role="artifact">
			<fo:table table-layout="fixed" width="100%">
				<fo:table-column column-width="50%"/>
				<fo:table-column column-width="50%"/>
				<fo:table-body>
					<fo:table-row>
						<fo:table-cell>
							<fo:block font-family="Arial, Helvetica, sans-serif" font-size="10pt" text-align="left"><fo:page-number/></fo:block>
						</fo:table-cell>
						<fo:table-cell>
							<fo:block font-family="Arial, Helvetica, sans-serif" font-size="10pt" text-align="right">© CIE, All rights reserved.</fo:block>
						</fo:table-cell>
					</fo:table-row>
				</fo:table-body>
			</fo:table>
		</fo:static-content>
	</xsl:template>

	<xsl:template name="insertFooterOddISO">
		<xsl:param name="num"/>
		<xsl:param name="font-weight" select="'bold'"/>
		<fo:static-content flow-name="footer-odd" role="artifact">
			<fo:table table-layout="fixed" width="100%">
				<fo:table-column column-width="50%"/>
				<fo:table-column column-width="50%"/>
				<fo:table-body>
					<fo:table-row>
						<fo:table-cell>
							<fo:block font-family="Arial, Helvetica, sans-serif" font-size="10pt" text-align="left">© CIE, All rights reserved.</fo:block>
						</fo:table-cell>
						<fo:table-cell>
							<fo:block font-family="Arial, Helvetica, sans-serif" font-size="10pt" text-align="right"><fo:page-number/></fo:block>
						</fo:table-cell>
					</fo:table-row>
				</fo:table-body>
			</fo:table>
		</fo:static-content>
	</xsl:template>

	<!-- CIE Technical Notes carry no ISO "Price based on ..." back page. -->
	<xsl:template name="back-page">
		<xsl:param name="num"/>
	</xsl:template>

	<!-- The CIE Foreword has no printed heading and is not listed in the
	     contents. -->
	<xsl:template match="mn:foreword/mn:fmt-title" priority="100"/>
	<xsl:template match="mn:foreword" mode="contents" priority="100"/>

	<!-- Contents: Arial Bold 10pt centred heading, regular-weight entries,
	     no "Page" column header. -->
	<xsl:attribute-set name="toc-title-style">
		<xsl:attribute name="text-align">center</xsl:attribute>
		<xsl:attribute name="font-size">10pt</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
		<xsl:attribute name="margin-top">0pt</xsl:attribute>
		<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
		<xsl:attribute name="role">SKIP</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template match="mn:preface//mn:clause[@type = 'toc']/mn:fmt-title" priority="100">
		<fo:block xsl:use-attribute-sets="toc-title-style">
			<fo:inline role="H1" text-transform="uppercase"><xsl:apply-templates/></fo:inline>
		</fo:block>
	</xsl:template>

	<xsl:attribute-set name="toc-style">
		<xsl:attribute name="font-weight">normal</xsl:attribute>
		<xsl:attribute name="role">SKIP</xsl:attribute>
	</xsl:attribute-set>

	<!-- Bibliography: CIE prints an unnumbered author-date reference list,
	     plain paragraphs in source order, under a left-aligned
	     "References" heading. -->
	<xsl:attribute-set name="bibliography-title-style">
		<xsl:attribute name="font-size">10pt</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
		<xsl:attribute name="text-align">left</xsl:attribute>
		<xsl:attribute name="space-before">12pt</xsl:attribute>
		<xsl:attribute name="space-after">6pt</xsl:attribute>
		<xsl:attribute name="margin-top">0pt</xsl:attribute>
		<xsl:attribute name="margin-bottom">6pt</xsl:attribute>
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
		<xsl:attribute name="role">H1</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_bibliography-title-style"/>

	<xsl:template match="mn:references[not(@normative='true')]" priority="100">
		<xsl:call-template name="setNamedDestination"/>
		<fo:block id="{@id}"/>
		<xsl:apply-templates select="mn:fmt-title[@columns = 1]"/>
		<fo:block xsl:use-attribute-sets="references-non-normative-style">
			<xsl:call-template name="refine_references-non-normative-style"/>
			<xsl:copy-of select="@role"/>
			<xsl:apply-templates select="node()[not(self::mn:fmt-title and @columns = 1)]"/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:references[not(@normative='true')]/mn:bibitem" priority="100">
		<xsl:call-template name="setNamedDestination"/>
		<fo:block id="{@id}" line-height="1.15" margin-bottom="10pt">
			<xsl:apply-templates select="mn:formattedref"/>
		</fo:block>
	</xsl:template>

	<!-- CIE prints preface page numbers in lower-case roman numerals; older
	     publications such as TN 001:2014 use upper-case numerals. A document
	     can opt in with :presentation-metadata-cie-preface-roman-case: upper. -->
	<xsl:variable name="cie_preface_roman_case" select="normalize-space(/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:cie-preface-roman-case)"/>
	<xsl:attribute-set name="page-sequence-preface">
		<xsl:attribute name="format">
			<xsl:choose>
				<xsl:when test="$cie_preface_roman_case = 'upper'">I</xsl:when>
				<xsl:otherwise>i</xsl:otherwise>
			</xsl:choose>
		</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="references-non-normative-style">
		<xsl:attribute name="space-before">0pt</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_references-non-normative-style"/>

	<!-- Denser boilerplate type, as CIE prints its organisation page. -->
	<xsl:attribute-set name="copyright-statement-style">
		<?extend?>
		<xsl:attribute name="font-size">8pt</xsl:attribute>
		<xsl:attribute name="line-height">1.15</xsl:attribute>
	</xsl:attribute-set>

	<!-- CIE prints document footnotes in 8pt Arial. -->
	<xsl:attribute-set name="fn-body-style">
		<xsl:attribute name="font-weight">normal</xsl:attribute>
		<xsl:attribute name="font-style">normal</xsl:attribute>
		<xsl:attribute name="text-indent">0</xsl:attribute>
		<xsl:attribute name="start-indent">0</xsl:attribute>
		<xsl:attribute name="font-size">8pt</xsl:attribute>
		<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
	</xsl:attribute-set>

	<!-- CIE sets the footnote label a space away from the footnote
	     text, rather than the ISO 3mm padding. -->
	<xsl:attribute-set name="fn-body-num-style">
		<xsl:attribute name="keep-with-next.within-line">always</xsl:attribute>
		<xsl:attribute name="padding-right">0.8mm</xsl:attribute>
	</xsl:attribute-set>


	<!-- CIE lists its unnumbered leading Summary section in CONTENTS; the
	     ISO base hides unnumbered clauses from the contents. -->
	<xsl:template match="*[mn:title or mn:fmt-title]" mode="contents" name="title_contents" priority="100">
		<xsl:variable name="level">
			<xsl:call-template name="getLevel">
				<xsl:with-param name="depth" select="mn:fmt-title/@depth | mn:title/@depth"/>
			</xsl:call-template>
		</xsl:variable>
		<xsl:variable name="section">
			<xsl:call-template name="getSection"/>
		</xsl:variable>
		<xsl:variable name="type">
			<xsl:choose>
				<xsl:when test="self::mn:indexsect">index</xsl:when>
				<xsl:when test="@type = 'section'"><xsl:value-of select="@type"/></xsl:when>
				<xsl:otherwise><xsl:value-of select="local-name()"/></xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:variable name="display">
			<xsl:choose>
				<xsl:when test="ancestor-or-self::mn:annex and $level &gt;= 2">false</xsl:when>
				<xsl:when test="ancestor-or-self::mn:introduction and $level &gt;= 2">false</xsl:when>
				<xsl:when test="$section = '' and $type = 'clause'">
					<xsl:choose>
						<xsl:when test="@unnumbered = 'true' and normalize-space(mn:fmt-title) = 'Summary' and $level &lt;= $toc_level">true</xsl:when>
						<xsl:otherwise>false</xsl:otherwise>
					</xsl:choose>
				</xsl:when>
				<xsl:when test="$level &lt;= $toc_level">true</xsl:when>
				<xsl:otherwise>false</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:variable name="skip">
			<xsl:choose>
				<xsl:when test="ancestor-or-self::mn:bibitem">true</xsl:when>
				<xsl:when test="ancestor-or-self::mn:term">true</xsl:when>
				<xsl:otherwise>false</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:if test="$skip = 'false'">
			<xsl:variable name="title">
				<xsl:call-template name="getName"/>
			</xsl:variable>
			<xsl:variable name="variant_title">
				<xsl:if test="not(self::mn:annex)">
					<xsl:copy-of select="mn:variant-title[@type = 'toc']/node()"/>
				</xsl:if>
			</xsl:variable>
			<xsl:variable name="root">
				<xsl:if test="ancestor-or-self::mn:preface">preface</xsl:if>
				<xsl:if test="ancestor-or-self::mn:annex">annex</xsl:if>
			</xsl:variable>
			<mnx:item id="{@id}" level="{$level}" section="{$section}" type="{$type}" root="{$root}" display="{$display}">
				<xsl:if test="$type = 'index'">
					<xsl:attribute name="level">1</xsl:attribute>
				</xsl:if>
				<mnx:title>
					<xsl:choose>
						<xsl:when test="normalize-space($variant_title) != ''">
							<xsl:apply-templates select="xalan:nodeset($variant_title)" mode="contents_item">
								<xsl:with-param name="element">
									<xsl:if test="$level = 1"><xsl:value-of select="$root"/></xsl:if>
								</xsl:with-param>
							</xsl:apply-templates>
						</xsl:when>
						<xsl:otherwise>
							<xsl:apply-templates select="xalan:nodeset($title)" mode="contents_item">
								<xsl:with-param name="element">
									<xsl:if test="$level = 1"><xsl:value-of select="$root"/></xsl:if>
								</xsl:with-param>
							</xsl:apply-templates>
						</xsl:otherwise>
					</xsl:choose>
				</mnx:title>
				<xsl:if test="$type != 'index'">
					<xsl:apply-templates mode="contents"/>
				</xsl:if>
			</mnx:item>
		</xsl:if>
	</xsl:template>


	<!-- Images inside table cells take their explicit AsciiDoc width
	     through content-width; plain width on fo:external-graphic does
	     not scale the image content in FOP. -->
	<xsl:template match="mn:image[ancestor::mn:table]" priority="100">
		<xsl:variable name="src">
			<xsl:call-template name="image_src"/>
		</xsl:variable>
		<xsl:variable name="width">
			<xsl:call-template name="setImageWidth"/>
		</xsl:variable>
		<fo:inline>
			<fo:external-graphic src="{$src}" fox:placement="Inline">
				<xsl:call-template name="addAltText"/>
				<xsl:if test="$width != ''">
					<xsl:attribute name="content-width"><xsl:value-of select="$width"/></xsl:attribute>
				</xsl:if>
			</fo:external-graphic>
		</fo:inline>
	</xsl:template>


	<!-- CIE annex headings print "Annex A" and the title without the
	     ISO "(informative)" obligation tag. -->
	<xsl:template match="mn:span[@class = 'fmt-obligation'] | mn:span[@class = 'obligation']" mode="update_xml_step1" priority="100"/>
	<xsl:template match="mn:span[@class = 'fmt-obligation'] | mn:span[@class = 'obligation']" priority="100"/>
	<xsl:template match="mn:span[@class = 'fmt-obligation']/text() | mn:span[@class = 'obligation']/text()" priority="100"/>
	<xsl:template match="mn:span[@class = 'fmt-obligation'] | mn:span[@class = 'obligation']" mode="contents_item" priority="100"/>
	<xsl:template match="mn:span[@class = 'fmt-obligation']/text() | mn:span[@class = 'obligation']/text()" mode="contents_item" priority="100"/>

</xsl:stylesheet>
