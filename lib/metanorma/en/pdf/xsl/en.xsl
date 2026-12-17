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
		xmlns:barcode="http://barcode4j.krysalis.org/ns"
		xmlns:redirect="http://xml.apache.org/xalan/redirect"
		exclude-result-prefixes="java"
		extension-element-prefixes="redirect"
		version="1.0">

	<!--
		EN (CEN/CENELEC) XSL-FO override over the ISO international-standard
		stylesheet: the trilingual CEN/CENELEC cover page (EUROPEAN STANDARD /
		NORME EUROPÉENNE / EUROPÄISCHE NORM, designation and date, the three
		official-language titles, the agency's management centre and
		exploitation notice) replaces the ISO cover, and the ISO inner cover
		page is suppressed.
	-->

	<xsl:template name="layout-master-set">
		<fo:layout-master-set>
			<fo:simple-page-master master-name="en-cover-page" page-width="{$pageWidth}mm" page-height="{$pageHeight}mm">
				<fo:region-body margin-top="15mm" margin-bottom="28.5mm" margin-left="25mm" margin-right="9.4mm"/>
				<fo:region-before region-name="header" extent="15mm"/>
				<fo:region-after region-name="footer" extent="28.5mm"/>
				<fo:region-start region-name="left-region" extent="25mm"/>
				<fo:region-end region-name="right-region" extent="9.4mm"/>
			</fo:simple-page-master>
		</fo:layout-master-set>
	</xsl:template>

	<xsl:template name="cover-pages">
		<xsl:param name="num"/>
		<xsl:variable name="bibdata" select="/mn:metanorma/mn:bibdata"/>
		<xsl:variable name="identifier" select="$bibdata/mn:docidentifier[@primary = 'true']"/>
		<xsl:variable name="designation" select="normalize-space($identifier)"/>
		<xsl:variable name="agency" select="normalize-space($identifier/@type)"/>
		<xsl:variable name="year" select="normalize-space($bibdata/mn:copyright/mn:from)"/>
		<xsl:variable name="doctype" select="normalize-space($bibdata/mn:ext/mn:doctype)"/>
		<xsl:variable name="lang" select="normalize-space($bibdata/mn:language)"/>
		<xsl:variable name="designation_short">
			<xsl:choose>
				<xsl:when test="contains($designation, ':')">
					<xsl:value-of select="substring-before($designation, ':')"/>
				</xsl:when>
				<xsl:otherwise><xsl:value-of select="$designation"/></xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:variable name="is_cwa">
			<xsl:if test="$doctype = 'european-workshop-agreement' or
				$doctype = 'international-workshop-agreement' or
				starts-with($designation, 'CWA')">true</xsl:if>
		</xsl:variable>
		<xsl:variable name="is_ts">
			<xsl:if test="$doctype = 'technical-specification' or contains($designation, '/TS') or contains($designation, 'TS ')"
				>true</xsl:if>
		</xsl:variable>
		<xsl:variable name="is_tr">
			<xsl:if test="$doctype = 'technical-report' or contains($designation, '/TR')"
				>true</xsl:if>
		</xsl:variable>
		<xsl:variable name="is_guide">
			<xsl:if test="$doctype = 'guide' or contains($designation, 'Guide')">true</xsl:if>
		</xsl:variable>
		<xsl:variable name="is_draft">
			<xsl:if test="number($bibdata/mn:status/mn:stage) &lt; 60">true</xsl:if>
		</xsl:variable>
		<xsl:variable name="cover_date">
			<xsl:choose>
				<xsl:when test="normalize-space($bibdata/mn:date[@type = 'confirmed']/mn:on) != ''">
					<xsl:call-template name="convertDate">
						<xsl:with-param name="date" select="$bibdata/mn:date[@type = 'confirmed']/mn:on"/>
						<xsl:with-param name="format">short</xsl:with-param>
					</xsl:call-template>
				</xsl:when>
				<xsl:otherwise>
					<xsl:call-template name="convertDate">
						<xsl:with-param name="date" select="$bibdata/mn:date[@type = 'updated']/mn:on"/>
						<xsl:with-param name="format">short</xsl:with-param>
					</xsl:call-template>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:variable name="ics">
			<xsl:for-each select="$bibdata/mn:ext/mn:ics/mn:code">
				<xsl:if test="position() != 1">; </xsl:if>
				<xsl:value-of select="normalize-space(.)"/>
			</xsl:for-each>
		</xsl:variable>
		<xsl:variable name="main_lang">
			<xsl:choose>
				<xsl:when test="$lang = 'fr' or $lang = 'de'"><xsl:value-of select="$lang"/></xsl:when>
				<xsl:otherwise>en</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<fo:page-sequence master-reference="en-cover-page" force-page-count="no-force" initial-page-number="1">
			<xsl:call-template name="refinePageSequenceCommon"/>
			<fo:static-content flow-name="footer" role="artifact">
				<fo:table table-layout="fixed" width="100%" role="SKIP" border-top="2pt solid black" font-size="8.5pt">
					<fo:table-column column-width="proportional-column-width(32)"/>
					<fo:table-column column-width="proportional-column-width(70)"/>
					<fo:table-column column-width="proportional-column-width(70)"/>
					<fo:table-body role="SKIP">
						<fo:table-row role="SKIP">
							<fo:table-cell role="SKIP" padding-top="4.5mm">
								<fo:block>
									<xsl:value-of select="concat('© ', $year, ' ', $agency)"/>
								</fo:block>
							</fo:table-cell>
							<fo:table-cell role="SKIP" padding-top="4.5mm">
								<fo:block>
									<xsl:choose>
										<xsl:when test="$agency = 'CENELEC'">All rights of exploitation in any form and by any means reserved worldwide for CENELEC Members.</xsl:when>
										<xsl:otherwise>All rights of exploitation in any form and by any means reserved worldwide for CEN national Members.</xsl:otherwise>
									</xsl:choose>
								</fo:block>
							</fo:table-cell>
							<fo:table-cell role="SKIP" padding-top="4.5mm" text-align="right">
								<fo:block>
									<xsl:text>Ref. No. </xsl:text>
									<xsl:value-of select="$designation"/>
									<xsl:if test="not(contains($designation, ':')) and $year != ''">
										<xsl:value-of select="concat(':', $year)"/>
									</xsl:if>
									<xsl:if test="$lang != ''">
										<xsl:value-of select="concat(' ', java:toUpperCase(java:java.lang.String.new(substring($lang, 1, 1))))"/>
									</xsl:if>
								</fo:block>
							</fo:table-cell>
						</fo:table-row>
					</fo:table-body>
				</fo:table>
			</fo:static-content>
			<fo:flow flow-name="xsl-region-body" role="SKIP" font-size="11pt">
				<fo:table table-layout="fixed" width="100%" role="SKIP" font-size="9pt" border-bottom="1.5pt solid black">
					<fo:table-column column-width="proportional-column-width(98)"/>
					<fo:table-column column-width="proportional-column-width(77)"/>
					<fo:table-body role="SKIP">
						<fo:table-row role="SKIP" height="10.5mm">
							<fo:table-cell role="SKIP" font-size="18pt">
								<fo:block>
									<xsl:call-template name="add-letter-spacing">
										<xsl:with-param name="text">
											<xsl:choose>
												<xsl:when test="$is_cwa = 'true'">CEN WORKSHOP AGREEMENT</xsl:when>
												<xsl:when test="$is_ts = 'true'">TECHNICAL SPECIFICATION</xsl:when>
												<xsl:when test="$is_tr = 'true'">TECHNICAL REPORT</xsl:when>
												<xsl:when test="$is_guide = 'true'">CEN-CENELEC GUIDE</xsl:when>
												<xsl:otherwise>EUROPEAN STANDARD</xsl:otherwise>
											</xsl:choose>
										</xsl:with-param>
										<xsl:with-param name="letter-spacing">-0.4mm</xsl:with-param>
									</xsl:call-template>
								</fo:block>
							</fo:table-cell>
							<fo:table-cell role="SKIP" font-size="20pt" font-weight="bold">
								<fo:block margin-top="-2mm">
									<xsl:call-template name="add-letter-spacing">
										<xsl:with-param name="text"><xsl:value-of select="$designation_short"/></xsl:with-param>
										<xsl:with-param name="letter-spacing">-0.2mm</xsl:with-param>
									</xsl:call-template>
								</fo:block>
							</fo:table-cell>
						</fo:table-row>
						<fo:table-row role="SKIP" height="10.5mm">
							<fo:table-cell role="SKIP" font-size="18pt">
								<fo:block>
									<xsl:call-template name="add-letter-spacing">
										<xsl:with-param name="text">
											<xsl:choose>
												<xsl:when test="$is_cwa = 'true'">ACCORD DE L'ATELIER CEN</xsl:when>
												<xsl:when test="$is_ts = 'true'">SPÉCIFICATION TECHNIQUE</xsl:when>
												<xsl:when test="$is_tr = 'true'">RAPPORT TECHNIQUE</xsl:when>
												<xsl:when test="$is_guide = 'true'">GUIDE</xsl:when>
												<xsl:otherwise>NORME EUROPÉENNE</xsl:otherwise>
											</xsl:choose>
										</xsl:with-param>
										<xsl:with-param name="letter-spacing">-0.4mm</xsl:with-param>
									</xsl:call-template>
								</fo:block>
							</fo:table-cell>
							<fo:table-cell role="SKIP">
								<fo:block><xsl:if test="$is_draft = 'true'">DRAFT</xsl:if></fo:block>
							</fo:table-cell>
						</fo:table-row>
						<fo:table-row role="SKIP">
							<fo:table-cell role="SKIP" font-size="18pt" padding-bottom="2.5mm">
								<fo:block>
									<xsl:call-template name="add-letter-spacing">
										<xsl:with-param name="text">
											<xsl:choose>
												<xsl:when test="$is_cwa = 'true'">CEN-WORKSHOP-VEREINBARUNG</xsl:when>
												<xsl:when test="$is_ts = 'true'">TECHNISCHE SPEZIFIKATION</xsl:when>
												<xsl:when test="$is_tr = 'true'">TECHNISCHER BERICHT</xsl:when>
												<xsl:when test="$is_guide = 'true'">LEITFADEN</xsl:when>
												<xsl:otherwise>EUROPÄISCHE NORM</xsl:otherwise>
											</xsl:choose>
										</xsl:with-param>
										<xsl:with-param name="letter-spacing">-0.4mm</xsl:with-param>
									</xsl:call-template>
								</fo:block>
							</fo:table-cell>
							<fo:table-cell role="SKIP" display-align="center" font-size="11pt" padding-bottom="2.5mm">
								<fo:block>
									<xsl:value-of select="normalize-space($cover_date)"/>
								</fo:block>
							</fo:table-cell>
						</fo:table-row>
					</fo:table-body>
				</fo:table>

				<fo:block font-size="10pt" margin-top="3.5mm" text-align-last="justify">
					<xsl:if test="normalize-space($ics) != ''">
						<xsl:value-of select="concat('ICS ', $ics)"/>
					</xsl:if>
				</fo:block>

				<fo:block text-align="center" margin-top="8mm">
					<xsl:choose>
						<xsl:when test="$lang = 'fr'">Version française</xsl:when>
						<xsl:when test="$lang = 'de'">Deutsche Fassung</xsl:when>
						<xsl:otherwise>English version</xsl:otherwise>
					</xsl:choose>
				</fo:block>

				<fo:block text-align="center" font-size="16pt" margin-top="4mm" line-height="1.17">
					<xsl:call-template name="en-title">
						<xsl:with-param name="lang" select="$main_lang"/>
					</xsl:call-template>
				</fo:block>

				<fo:table table-layout="fixed" width="100%" role="SKIP" font-size="9pt" margin-top="5mm" margin-bottom="7mm">
					<fo:table-column column-width="proportional-column-width(75)"/>
					<fo:table-column column-width="proportional-column-width(24)"/>
					<fo:table-column column-width="proportional-column-width(75)"/>
					<fo:table-body role="SKIP">
						<fo:table-row role="SKIP">
							<fo:table-cell role="SKIP" text-align="center" padding-left="1mm">
								<fo:block>
									<xsl:choose>
										<xsl:when test="$main_lang = 'fr'">
											<xsl:call-template name="en-title">
												<xsl:with-param name="lang">en</xsl:with-param>
											</xsl:call-template>
										</xsl:when>
										<xsl:otherwise>
											<xsl:call-template name="en-title">
												<xsl:with-param name="lang">fr</xsl:with-param>
											</xsl:call-template>
										</xsl:otherwise>
									</xsl:choose>
								</fo:block>
							</fo:table-cell>
							<fo:table-cell role="SKIP">
								<fo:block>&#xa0;</fo:block>
							</fo:table-cell>
							<fo:table-cell role="SKIP" text-align="center" padding-right="1mm">
								<fo:block>
									<xsl:choose>
										<xsl:when test="$main_lang = 'de'">
											<xsl:call-template name="en-title">
												<xsl:with-param name="lang">en</xsl:with-param>
											</xsl:call-template>
										</xsl:when>
										<xsl:otherwise>
											<xsl:call-template name="en-title">
												<xsl:with-param name="lang">de</xsl:with-param>
											</xsl:call-template>
										</xsl:otherwise>
									</xsl:choose>
								</fo:block>
							</fo:table-cell>
						</fo:table-row>
					</fo:table-body>
				</fo:table>

				<!-- Cover endorsement text, when the wrapper carries one. -->
				<xsl:if test="/mn:metanorma/mn:preface/mn:clause[@type = 'endorsement']/node()">
					<fo:block-container line-height="1.17" font-size="9pt">
						<xsl:apply-templates select="/mn:metanorma/mn:preface/mn:clause[@type = 'endorsement']/node()"/>
					</fo:block-container>
				</xsl:if>

				<!-- CEN / CENELEC logos and management centre -->
				<fo:block-container position="absolute" height="{$pageHeight - $marginTop - $marginBottom - 2}mm" width="176mm" display-align="after" role="SKIP">
					<xsl:choose>
						<xsl:when test="$is_cwa = 'true'">
							<fo:block text-align="center" font-size="9pt" font-weight="bold" margin-bottom="9mm">
								<fo:block>EUROPEAN COMMITTEE FOR STANDARDIZATION</fo:block>
								<fo:block>COMITÉ EUROPÉEN DE NORMALISATION</fo:block>
								<fo:block>EUROPÄISCHES KOMITEE FÜR NORMUNG</fo:block>
							</fo:block>
						</xsl:when>
						<xsl:otherwise>
							<fo:table table-layout="fixed" width="100%" role="SKIP" margin-bottom="9mm">
								<fo:table-column column-width="proportional-column-width(27)"/>
								<fo:table-column column-width="proportional-column-width(54)"/>
								<fo:table-column column-width="proportional-column-width(67)"/>
								<fo:table-column column-width="proportional-column-width(27)"/>
								<fo:table-body role="SKIP">
									<fo:table-row role="SKIP">
										<fo:table-cell role="SKIP">
											<fo:block>&#xa0;</fo:block>
										</fo:table-cell>
										<fo:table-cell role="SKIP" text-align="center">
											<fo:block font-size="0pt">
												<xsl:choose>
													<xsl:when test="$agency = 'CENELEC'">
														<fo:external-graphic src="{$CENELEC-Logo}" content-width="48mm" content-height="scale-to-fit" scaling="uniform" fox:alt-text="Image Logo CENELEC" fox:placement="Block"/>
													</xsl:when>
													<xsl:otherwise>
														<fo:instream-foreign-object content-width="36mm" fox:alt-text="Image Logo CEN" fox:placement="Block">
															<xsl:copy-of select="$CEN-Logo"/>
														</fo:instream-foreign-object>
													</xsl:otherwise>
												</xsl:choose>
											</fo:block>
										</fo:table-cell>
										<fo:table-cell role="SKIP">
											<fo:block>&#xa0;</fo:block>
										</fo:table-cell>
										<fo:table-cell role="SKIP">
											<fo:block>&#xa0;</fo:block>
										</fo:table-cell>
									</fo:table-row>
								</fo:table-body>
							</fo:table>
						</xsl:otherwise>
					</xsl:choose>

					<fo:block text-align="center" font-size="9pt" font-weight="bold" margin-bottom="7mm">
						<fo:block><xsl:choose><xsl:when test="$agency = 'CENELEC'">CEN-CENELEC Management Centre:</xsl:when><xsl:otherwise>CEN-CENELEC Management Centre:</xsl:otherwise></xsl:choose></fo:block>
						<fo:block>Rue de la Science 23, B-1040 Brussels</fo:block>
					</fo:block>
				</fo:block-container>
			</fo:flow>
		</fo:page-sequence>
	</xsl:template>

	<!-- The European Standard has a single cover page: no ISO inner cover. -->
	<xsl:template name="inner-cover-pages">
		<xsl:param name="num"/>
	</xsl:template>

	<xsl:template name="en-title">
		<xsl:param name="lang"/>
		<xsl:variable name="intro" select="normalize-space(/mn:metanorma/mn:bibdata/mn:title[@language = $lang and @type = 'title-intro'])"/>
		<xsl:variable name="main" select="normalize-space(/mn:metanorma/mn:bibdata/mn:title[@language = $lang and @type = 'title-main'])"/>
		<xsl:variable name="full" select="normalize-space(/mn:metanorma/mn:bibdata/mn:title[@language = $lang and @type = 'main'])"/>
		<xsl:choose>
			<xsl:when test="$intro != '' and $main != ''"><xsl:value-of select="concat($intro, ' - ', $main)"/></xsl:when>
			<xsl:when test="$main != ''"><xsl:value-of select="$main"/></xsl:when>
			<xsl:when test="$intro != ''"><xsl:value-of select="$intro"/></xsl:when>
			<xsl:otherwise><xsl:value-of select="$full"/></xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- CEN / CENELEC logo resources (vector CEN mark, CENELEC mark). -->
	<xsl:variable name="CEN-Logo">
		<svg id="a" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 102.78 80.28" width="102.78" height="80.28">
			<polyline points="10.44 0 10.44 70.5 13.44 69.12 17.04 67.38 19.02 66.48 21.24 65.46 23.58 64.44 25.98 63.36 28.56 62.34 31.2 61.26 36.72 58.98 39.6 57.9 45.6 55.74 48.6 54.78 50.28 54.18 51.96 53.64 55.32 52.62 57 52.14 58.68 51.72 61.98 50.76 65.28 49.92 66.9 49.56 68.52 49.14 70.02 48.78 71.58 48.48 74.64 47.76 77.52 47.16 80.28 46.56 85.26 45.6 89.46 44.76 91.14 44.4 92.7 44.04 92.7 0 10.44 0" style="fill-rule: evenodd; stroke-width: 0px;"/>
			<polyline points="64.68 22.68 64.68 22.38 64.74 22.02 64.74 21.18 64.86 20.94 64.98 20.34 65.52 18.72 65.82 18.24 66.06 17.7 66.36 17.22 66.72 16.74 67.08 16.32 67.5 15.84 67.8 15.42 68.28 15.06 68.76 14.64 69.3 14.28 69.72 13.86 71.34 12.96 71.94 12.66 72.54 12.48 73.2 12.18 73.8 12 74.46 11.88 75.78 11.52 76.44 11.4 77.16 11.4 77.82 11.34 79.26 11.34 79.98 11.4 80.7 11.4 81.36 11.52 82.68 11.88 83.34 12 83.94 12.18 84.54 12.48 85.14 12.66 86.34 13.26 86.82 13.56 87.36 13.86 87.84 14.28 88.38 14.64 88.86 15.06 89.64 15.84 90.06 16.32 90.42 16.74 90.78 17.22 91.08 17.7 91.32 18.24 91.62 18.72 92.16 20.34 92.22 20.94 92.28 21.48 92.4 22.02 92.4 39 92.4 38.94 86.52 38.94 86.52 39 86.52 24.54 86.4 23.7 86.4 23.34 86.16 22.62 85.98 22.26 85.92 21.9 85.74 21.54 85.38 20.94 85.14 20.58 84.66 19.98 84.18 19.44 83.58 18.9 83.28 18.72 82.98 18.48 82.68 18.3 82.32 18.12 82.02 17.94 81.3 17.58 80.94 17.52 80.52 17.4 80.16 17.34 79.8 17.22 79.32 17.22 79.02 17.16 78.12 17.16 77.7 17.22 77.34 17.22 76.92 17.34 76.56 17.4 76.2 17.52 75.84 17.58 74.76 18.12 74.46 18.3 74.1 18.48 73.8 18.72 73.5 18.9 72.9 19.44 72.66 19.68 71.94 20.58 71.76 20.94 71.52 21.24 71.16 21.9 70.8 22.98 70.74 23.34 70.68 23.7 70.56 24.54 70.56 39 48.6 39 47.88 38.94 47.22 38.88 46.5 38.76 45.9 38.64 45.18 38.4 44.82 38.34 44.52 38.22 43.86 37.98 43.26 37.62 42.06 37.02 41.52 36.66 40.98 36.36 40.44 35.88 39.9 35.46 39.42 34.98 39 34.5 38.52 34.02 38.16 33.48 37.74 32.88 37.38 32.4 37.08 31.8 36.72 31.2 36.48 30.6 36.24 29.94 36 29.34 35.76 28.68 35.64 27.96 35.52 27.3 35.46 26.58 35.4 25.86 35.4 24.48 35.46 23.76 35.52 23.04 35.64 22.44 35.76 21.72 36 21.06 36.12 20.7 36.48 19.8 36.72 19.14 37.08 18.6 37.38 18 37.74 17.46 38.16 16.92 38.52 16.32 40.38 14.46 40.98 14.1 41.46 13.68 42.06 13.32 43.26 12.72 43.8 12.42 44.22 12.3 45.12 11.94 45.78 11.82 46.5 11.58 47.16 11.46 47.82 11.4 48.54 11.34 49.98 11.34 50.7 11.4 51.36 11.46 52.02 11.58 52.68 11.82 52.98 11.88 53.4 11.94 54.6 12.42 55.26 12.72 56.46 13.32 57 13.68 57.54 14.1 58.08 14.46 58.62 14.94 59.04 15.42 59.52 15.84 59.94 16.32 60.3 16.92 60.72 17.46 61.08 18 61.44 18.6 61.68 19.14 61.98 19.8 62.28 20.4 62.46 21.06 62.7 21.72 62.82 22.44 62.94 23.04 63.06 23.76 63.06 24.48 63.12 25.2 63.12 27.66 63.18 28.56 42.6 28.56 42.78 28.86 42.84 29.04 43.14 29.52 43.74 30.36 44.88 31.5 45.3 31.86 45.78 32.1 46.2 32.34 46.74 32.52 47.22 32.76 47.7 32.88 48.3 33 48.54 33.06 48.84 33.06 49.44 33.12 57.06 33.12 64.68 33.18 64.68 22.68" style="fill: #fff; fill-rule: evenodd; stroke-width: 0px;"/>
			<polyline points="42.84 23.28 55.92 23.28 55.8 22.62 55.62 21.96 55.38 21.42 55.08 20.88 54.78 20.28 54.42 19.86 53.7 18.9 53.22 18.6 52.74 18.24 52.26 17.94 51.66 17.7 51.12 17.46 50.58 17.34 50.28 17.28 50.04 17.22 48.78 17.22 47.58 17.46 47.1 17.7 46.5 17.94 46.02 18.24 45.6 18.6 45.12 18.9 44.28 19.86 43.92 20.28 43.62 20.88 43.32 21.42 43.02 22.32 42.9 22.62 42.84 22.92 42.84 23.28" style="fill-rule: evenodd; stroke-width: 0px;"/>
			<polyline points="21.96 11.34 21.36 11.4 20.76 11.4 20.52 11.46 20.16 11.52 19.92 11.58 19.62 11.64 18 12.18 17.46 12.48 16.98 12.78 16.5 13.02 16.02 13.38 15.6 13.74 14.64 14.58 14.28 14.94 13.92 15.42 13.5 15.9 13.14 16.38 12.54 17.46 12.18 18 11.22 20.4 11.04 21.06 10.92 21.72 10.74 22.44 10.68 23.04 10.62 23.76 10.56 24.48 10.56 25.86 10.62 26.58 10.68 27.3 10.74 27.96 10.92 28.62 11.04 29.28 11.22 29.94 11.7 31.14 11.94 31.8 12.18 32.34 12.54 32.88 12.84 33.48 13.14 33.96 13.5 34.5 13.92 34.98 14.28 35.46 14.64 35.88 15.12 36.3 15.6 36.66 16.02 36.96 16.5 37.32 17.46 37.92 18 38.16 18.54 38.34 19.08 38.58 19.62 38.7 19.92 38.76 20.16 38.82 20.52 38.88 20.76 38.94 21.36 38.94 21.66 39 36.72 39 36.72 33.18 23.82 33.18 23.4 33.12 23.04 33.06 22.62 33 21.9 32.76 21.48 32.64 21.18 32.52 20.88 32.34 20.52 32.16 19.86 31.8 18.96 31.08 18.42 30.54 18.18 30.24 18 29.94 17.7 29.58 17.34 28.98 17.04 28.26 16.86 27.9 16.74 27.54 16.62 26.82 16.5 26.4 16.44 26.04 16.44 25.62 16.38 25.2 16.44 24.72 16.44 24.36 16.5 24 16.62 23.58 16.68 23.22 16.74 22.8 16.86 22.44 17.04 22.08 17.34 21.36 17.52 21.06 17.7 20.7 18 20.4 18.18 20.16 18.42 19.86 19.26 19.02 19.86 18.6 20.16 18.36 20.88 18 21.18 17.88 21.48 17.7 21.9 17.58 22.26 17.46 22.62 17.4 23.04 17.34 23.4 17.22 36.72 17.22 36.66 17.22 36.66 11.34 36.72 11.34 21.96 11.34" style="fill: #fff; fill-rule: evenodd; stroke-width: 0px;"/>
			<rect x="9.42" y="22.56" width="2.22" height="5.4" style="fill: #fff; stroke-width: 0px;"/>
			<rect x="89.64" y="21.72" width="3.48" height="17.22" style="fill: #fff; stroke-width: 0px;"/>
			<polyline points="10.74 80.28 10.68 74.1 8.28 74.46 5.64 75.42 .72 77.52 0 77.4 2.76 75.78 5.76 74.34 8.76 73.02 11.76 71.94 15.06 70.8 18.36 69.78 21.72 68.76 24.96 67.62 29.64 65.22 31.62 64.98 32.46 64.14 33.48 63.72 35.76 63.18 36.9 62.46 38.52 61.86 41.76 60.96 47.76 58.74 53.88 56.58 58.08 55.56 62.34 54.3 66.6 53.16 70.86 52.62 87.54 49.02 90.48 48.78 93.48 48.9 100.2 48.72 100.32 48.54 101.82 48.66 102.6 48.96 102.72 49.26 102.78 49.62 100.62 49.68 100.62 49.92 101.4 50.52 99.6 50.58 98.7 50.64 97.56 50.82 93.12 51 93 80.28 10.74 80.28" style="fill-rule: evenodd; stroke-width: 0px;"/>
		</svg>
	</xsl:variable>
	
	<xsl:variable name="CENELEC-Logo">
		<xsl:text>data:image/png;base64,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</xsl:text>
	</xsl:variable>

</xsl:stylesheet>
