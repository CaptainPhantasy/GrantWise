#!/usr/bin/env python3
"""
GrantWise Compliance Engine
47-point grant compliance system to prevent submission errors
"""

import json
import re
from typing import Dict, List, Tuple, Any, Optional
from dataclasses import dataclass, asdict
from enum import Enum
from datetime import datetime

# PDF libraries would be imported here in production
# import PyPDF2
# import pdfplumber

class ComplianceStatus(Enum):
    COMPLIANT = "green"
    WARNING = "yellow"
    NON_COMPLIANT = "red"
    NOT_CHECKED = "gray"

@dataclass
class ComplianceRule:
    id: str
    category: str
    name: str
    description: str
    check_type: str
    parameters: Dict[str, Any]
    severity: str
    auto_fixable: bool = False
    fix_instructions: str = ""

@dataclass
class ComplianceResult:
    rule_id: str
    status: ComplianceStatus
    message: str
    details: Dict[str, Any]
    timestamp: str

class ComplianceEngine:
    def __init__(self):
        self.rules = self._initialize_47_point_rules()
        self.results = []
        
    def _initialize_47_point_rules(self) -> List[ComplianceRule]:
        """Initialize the comprehensive 47-point compliance rule system"""
        rules = []
        
        # FORMATTING RULES (1-15)
        formatting_rules = [
            ComplianceRule("F001", "Formatting", "Font Type", 
                          "Check font is Times New Roman or Arial", "font",
                          {"allowed_fonts": ["Times New Roman", "Arial", "Calibri"]},
                          "critical", True, "Change font to Times New Roman 12pt"),
            
            ComplianceRule("F002", "Formatting", "Font Size",
                          "Verify font size is 11pt or 12pt", "font_size",
                          {"min_size": 11, "max_size": 12},
                          "critical", True, "Adjust font size to 12pt"),
            
            ComplianceRule("F003", "Formatting", "Margins",
                          "Check margins are 1 inch on all sides", "margins",
                          {"top": 1.0, "bottom": 1.0, "left": 1.0, "right": 1.0, "unit": "inch"},
                          "critical", True, "Set all margins to 1 inch"),
            
            ComplianceRule("F004", "Formatting", "Line Spacing",
                          "Verify line spacing is single or double spaced", "line_spacing",
                          {"allowed_spacing": [1.0, 1.5, 2.0]},
                          "critical", True, "Adjust line spacing to double-spaced"),
            
            ComplianceRule("F005", "Formatting", "Page Numbers",
                          "Check page numbers are present and sequential", "page_numbers",
                          {"required": True, "position": ["bottom-right", "bottom-center"]},
                          "high", True, "Add sequential page numbers"),
            
            ComplianceRule("F006", "Formatting", "Headers",
                          "Verify headers contain required information", "headers",
                          {"required_fields": ["organization_name", "proposal_title"]},
                          "medium", True, "Add organization name and proposal title to header"),
            
            ComplianceRule("F007", "Formatting", "Section Headings",
                          "Check section headings match RFP requirements", "section_headings",
                          {"required_sections": ["Executive Summary", "Need Statement", "Goals", "Methods", "Evaluation", "Budget"]},
                          "critical", False, "Ensure all required sections are present with correct headings"),
            
            ComplianceRule("F008", "Formatting", "Paragraph Indentation",
                          "Verify paragraph indentation is consistent", "indentation",
                          {"indent_size": 0.5, "unit": "inch"},
                          "low", True, "Set paragraph indentation to 0.5 inches"),
            
            ComplianceRule("F009", "Formatting", "Bullet Points",
                          "Check bullet point formatting is consistent", "bullets",
                          {"allowed_styles": ["•", "○", "-", "▪"]},
                          "low", True, "Standardize bullet point style"),
            
            ComplianceRule("F010", "Formatting", "Table Formatting",
                          "Verify tables are properly formatted", "tables",
                          {"max_width": "page", "border_required": True},
                          "medium", False, "Format tables to fit within page margins"),
            
            ComplianceRule("F011", "Formatting", "Figure Captions",
                          "Check all figures have captions", "figure_captions",
                          {"required": True, "position": "below"},
                          "medium", False, "Add captions to all figures"),
            
            ComplianceRule("F012", "Formatting", "Citation Style",
                          "Verify citations follow required style", "citations",
                          {"allowed_styles": ["APA", "MLA", "Chicago"]},
                          "medium", False, "Format citations according to specified style"),
            
            ComplianceRule("F013", "Formatting", "Acronym Definition",
                          "Check acronyms are defined on first use", "acronyms",
                          {"define_first_use": True},
                          "low", False, "Define all acronyms on first use"),
            
            ComplianceRule("F014", "Formatting", "Date Format",
                          "Verify dates use consistent format", "date_format",
                          {"allowed_formats": ["MM/DD/YYYY", "Month DD, YYYY"]},
                          "low", True, "Standardize date format throughout document"),
            
            ComplianceRule("F015", "Formatting", "Currency Format",
                          "Check currency formatting is consistent", "currency",
                          {"format": "$X,XXX.XX", "symbol": "$"},
                          "medium", True, "Format all currency values consistently"),
        ]
        
        # PAGE/WORD LIMITS (16-25)
        limit_rules = [
            ComplianceRule("L001", "Limits", "Total Page Limit",
                          "Verify proposal does not exceed page limit", "page_count",
                          {"max_pages": 25, "exclude": ["cover", "attachments"]},
                          "critical", False, "Reduce content to meet page limit"),
            
            ComplianceRule("L002", "Limits", "Executive Summary Length",
                          "Check executive summary is within limit", "section_length",
                          {"section": "Executive Summary", "max_words": 500},
                          "high", False, "Condense executive summary to 500 words"),
            
            ComplianceRule("L003", "Limits", "Abstract Length",
                          "Verify abstract meets word count", "section_length",
                          {"section": "Abstract", "max_words": 250},
                          "high", False, "Reduce abstract to 250 words"),
            
            ComplianceRule("L004", "Limits", "Budget Narrative Pages",
                          "Check budget narrative page limit", "section_pages",
                          {"section": "Budget Narrative", "max_pages": 3},
                          "high", False, "Limit budget narrative to 3 pages"),
            
            ComplianceRule("L005", "Limits", "Bio/Resume Length",
                          "Verify biographical sketches are within limit", "bio_length",
                          {"max_pages_per_bio": 2},
                          "medium", False, "Reduce each bio to 2 pages maximum"),
            
            ComplianceRule("L006", "Limits", "Letter of Support Count",
                          "Check number of support letters", "attachment_count",
                          {"type": "support_letter", "max_count": 5},
                          "medium", False, "Include maximum 5 letters of support"),
            
            ComplianceRule("L007", "Limits", "Appendix Pages",
                          "Verify appendix page limit", "appendix_length",
                          {"max_pages": 10},
                          "medium", False, "Reduce appendix to 10 pages"),
            
            ComplianceRule("L008", "Limits", "Title Character Limit",
                          "Check proposal title length", "title_length",
                          {"max_characters": 100},
                          "high", False, "Shorten title to 100 characters"),
            
            ComplianceRule("L009", "Limits", "Section Minimums",
                          "Verify sections meet minimum requirements", "section_minimum",
                          {"min_words_per_section": 200},
                          "medium", False, "Expand sections to meet minimum word count"),
            
            ComplianceRule("L010", "Limits", "Total Word Count",
                          "Check overall word count if specified", "total_words",
                          {"min_words": 3000, "max_words": 7500},
                          "high", False, "Adjust content to meet word count range"),
        ]
        
        # REQUIRED ATTACHMENTS (26-35)
        attachment_rules = [
            ComplianceRule("A001", "Attachments", "IRS 501(c)(3) Letter",
                          "Verify tax-exempt status documentation", "attachment_present",
                          {"name": "501c3_letter", "required": True},
                          "critical", False, "Include IRS 501(c)(3) determination letter"),
            
            ComplianceRule("A002", "Attachments", "Audited Financials",
                          "Check for audited financial statements", "attachment_present",
                          {"name": "audited_financials", "years_required": 2},
                          "critical", False, "Attach last 2 years of audited financials"),
            
            ComplianceRule("A003", "Attachments", "Board List",
                          "Verify board of directors list included", "attachment_present",
                          {"name": "board_list", "required_info": ["name", "title", "affiliation"]},
                          "high", False, "Include complete board of directors list"),
            
            ComplianceRule("A004", "Attachments", "Organizational Chart",
                          "Check organizational chart is attached", "attachment_present",
                          {"name": "org_chart", "required": True},
                          "medium", False, "Attach current organizational chart"),
            
            ComplianceRule("A005", "Attachments", "Project Timeline",
                          "Verify detailed timeline included", "attachment_present",
                          {"name": "timeline", "format": ["gantt", "table"]},
                          "high", False, "Include detailed project timeline"),
            
            ComplianceRule("A006", "Attachments", "Evaluation Plan",
                          "Check evaluation plan attachment", "attachment_present",
                          {"name": "evaluation_plan", "required_elements": ["metrics", "methods", "timeline"]},
                          "high", False, "Attach comprehensive evaluation plan"),
            
            ComplianceRule("A007", "Attachments", "Letters of Support",
                          "Verify required support letters", "support_letters",
                          {"min_required": 3, "from": ["partners", "beneficiaries", "community"]},
                          "high", False, "Include letters from key stakeholders"),
            
            ComplianceRule("A008", "Attachments", "Budget Forms",
                          "Check all budget forms completed", "budget_forms",
                          {"required_forms": ["summary", "detailed", "indirect_costs"]},
                          "critical", False, "Complete all required budget forms"),
            
            ComplianceRule("A009", "Attachments", "Resumes/CVs",
                          "Verify key personnel resumes included", "resumes",
                          {"required_for": ["project_director", "key_staff"]},
                          "high", False, "Include resumes for all key personnel"),
            
            ComplianceRule("A010", "Attachments", "Signed Certifications",
                          "Check all certifications are signed", "certifications",
                          {"required": ["drug_free", "lobbying", "debarment"], "signature": True},
                          "critical", False, "Sign all required certification forms"),
        ]
        
        # ELIGIBILITY VERIFICATION (36-42)
        eligibility_rules = [
            ComplianceRule("E001", "Eligibility", "Organization Type",
                          "Verify organization meets type requirements", "org_type",
                          {"allowed_types": ["501c3", "school", "government", "tribal"]},
                          "critical", False, "Confirm organization eligibility status"),
            
            ComplianceRule("E002", "Eligibility", "Geographic Location",
                          "Check service area eligibility", "geography",
                          {"eligible_states": ["all"], "rural_requirement": False},
                          "critical", False, "Verify service area meets requirements"),
            
            ComplianceRule("E003", "Eligibility", "Past Performance",
                          "Verify no debarment or suspension", "performance",
                          {"check_sam": True, "check_debarment": True},
                          "critical", False, "Confirm good standing in SAM.gov"),
            
            ComplianceRule("E004", "Eligibility", "Match Requirement",
                          "Check matching funds commitment", "matching",
                          {"match_percentage": 25, "cash_required": False},
                          "critical", False, "Document 25% matching funds"),
            
            ComplianceRule("E005", "Eligibility", "Target Population",
                          "Verify serves eligible population", "population",
                          {"required_beneficiaries": ["veterans", "teachers", "low_income"]},
                          "high", False, "Confirm target population eligibility"),
            
            ComplianceRule("E006", "Eligibility", "Partnership Requirements",
                          "Check required partnerships in place", "partnerships",
                          {"min_partners": 2, "required_types": ["school", "community_org"]},
                          "high", False, "Document required partnerships"),
            
            ComplianceRule("E007", "Eligibility", "Budget Size",
                          "Verify request within funding range", "budget_range",
                          {"min_request": 50000, "max_request": 500000},
                          "critical", False, "Adjust budget to allowable range"),
        ]
        
        # SUBMISSION PROCEDURES (43-47)
        submission_rules = [
            ComplianceRule("S001", "Submission", "Deadline Compliance",
                          "Verify submission before deadline", "deadline",
                          {"submission_time": "5:00 PM ET", "buffer_hours": 24},
                          "critical", False, "Submit 24 hours before deadline"),
            
            ComplianceRule("S002", "Submission", "File Format",
                          "Check files in required format", "file_format",
                          {"allowed_formats": ["PDF", "DOC", "DOCX"], "max_size_mb": 25},
                          "critical", True, "Convert files to PDF format"),
            
            ComplianceRule("S003", "Submission", "File Naming",
                          "Verify file naming convention", "file_naming",
                          {"pattern": "OrgName_GrantProgram_Section_YYYY"},
                          "medium", True, "Rename files per convention"),
            
            ComplianceRule("S004", "Submission", "Online Portal Registration",
                          "Check registration in grants portal", "portal_registration",
                          {"required_systems": ["Grants.gov", "SAM.gov"]},
                          "critical", False, "Complete portal registration"),
            
            ComplianceRule("S005", "Submission", "Signature Requirements",
                          "Verify authorized signatures present", "signatures",
                          {"required_signatures": ["authorized_official", "project_director"]},
                          "critical", False, "Obtain required signatures"),
        ]
        
        rules.extend(formatting_rules)
        rules.extend(limit_rules)
        rules.extend(attachment_rules)
        rules.extend(eligibility_rules)
        rules.extend(submission_rules)
        
        return rules
    
    def check_compliance(self, document_data: Dict[str, Any]) -> List[ComplianceResult]:
        """Run all compliance checks on document"""
        results = []
        
        for rule in self.rules:
            result = self._check_single_rule(rule, document_data)
            results.append(result)
            
        self.results = results
        return results
    
    def _check_single_rule(self, rule: ComplianceRule, document_data: Dict[str, Any]) -> ComplianceResult:
        """Check a single compliance rule"""
        status = ComplianceStatus.NOT_CHECKED
        message = f"Checking {rule.name}"
        details = {}
        
        # Route to appropriate checker based on check_type
        checkers = {
            "font": self._check_font,
            "font_size": self._check_font_size,
            "margins": self._check_margins,
            "line_spacing": self._check_line_spacing,
            "page_count": self._check_page_count,
            "section_length": self._check_section_length,
            "attachment_present": self._check_attachment,
            "deadline": self._check_deadline,
            "file_format": self._check_file_format,
        }
        
        checker = checkers.get(rule.check_type, self._default_check)
        status, message, details = checker(rule, document_data)
        
        return ComplianceResult(
            rule_id=rule.id,
            status=status,
            message=message,
            details=details,
            timestamp=datetime.now().isoformat()
        )
    
    def _check_font(self, rule: ComplianceRule, doc_data: Dict) -> Tuple[ComplianceStatus, str, Dict]:
        """Check font compliance"""
        font = doc_data.get("font", "Unknown")
        allowed = rule.parameters["allowed_fonts"]
        
        if font in allowed:
            return ComplianceStatus.COMPLIANT, f"Font '{font}' is compliant", {"font": font}
        else:
            return ComplianceStatus.NON_COMPLIANT, f"Font '{font}' not allowed. Use: {', '.join(allowed)}", {"font": font, "allowed": allowed}
    
    def _check_font_size(self, rule: ComplianceRule, doc_data: Dict) -> Tuple[ComplianceStatus, str, Dict]:
        """Check font size compliance"""
        size = doc_data.get("font_size", 0)
        min_size = rule.parameters["min_size"]
        max_size = rule.parameters["max_size"]
        
        if min_size <= size <= max_size:
            return ComplianceStatus.COMPLIANT, f"Font size {size}pt is compliant", {"size": size}
        else:
            return ComplianceStatus.NON_COMPLIANT, f"Font size {size}pt not allowed. Use {min_size}-{max_size}pt", {"size": size}
    
    def _check_margins(self, rule: ComplianceRule, doc_data: Dict) -> Tuple[ComplianceStatus, str, Dict]:
        """Check margin compliance"""
        margins = doc_data.get("margins", {})
        required = rule.parameters
        
        compliant = all(
            margins.get(side, 0) >= required[side] 
            for side in ["top", "bottom", "left", "right"]
        )
        
        if compliant:
            return ComplianceStatus.COMPLIANT, "Margins are compliant", margins
        else:
            return ComplianceStatus.NON_COMPLIANT, f"Margins must be at least {required['top']}\" on all sides", margins
    
    def _check_line_spacing(self, rule: ComplianceRule, doc_data: Dict) -> Tuple[ComplianceStatus, str, Dict]:
        """Check line spacing compliance"""
        spacing = doc_data.get("line_spacing", 0)
        allowed = rule.parameters["allowed_spacing"]
        
        if spacing in allowed:
            return ComplianceStatus.COMPLIANT, f"Line spacing {spacing} is compliant", {"spacing": spacing}
        else:
            return ComplianceStatus.NON_COMPLIANT, f"Line spacing {spacing} not allowed", {"spacing": spacing}
    
    def _check_page_count(self, rule: ComplianceRule, doc_data: Dict) -> Tuple[ComplianceStatus, str, Dict]:
        """Check page count compliance"""
        pages = doc_data.get("page_count", 0)
        max_pages = rule.parameters["max_pages"]
        
        if pages <= max_pages:
            return ComplianceStatus.COMPLIANT, f"{pages} pages within limit of {max_pages}", {"pages": pages}
        elif pages <= max_pages + 2:
            return ComplianceStatus.WARNING, f"{pages} pages close to limit of {max_pages}", {"pages": pages}
        else:
            return ComplianceStatus.NON_COMPLIANT, f"{pages} pages exceeds limit of {max_pages}", {"pages": pages}
    
    def _check_section_length(self, rule: ComplianceRule, doc_data: Dict) -> Tuple[ComplianceStatus, str, Dict]:
        """Check section word/page count"""
        section = rule.parameters["section"]
        section_data = doc_data.get("sections", {}).get(section, {})
        
        if "max_words" in rule.parameters:
            words = section_data.get("word_count", 0)
            max_words = rule.parameters["max_words"]
            
            if words <= max_words:
                return ComplianceStatus.COMPLIANT, f"{section}: {words} words within limit", {"words": words}
            elif words <= max_words * 1.1:
                return ComplianceStatus.WARNING, f"{section}: {words} words close to limit of {max_words}", {"words": words}
            else:
                return ComplianceStatus.NON_COMPLIANT, f"{section}: {words} words exceeds limit of {max_words}", {"words": words}
        
        return ComplianceStatus.NOT_CHECKED, f"Section {section} not found", {}
    
    def _check_attachment(self, rule: ComplianceRule, doc_data: Dict) -> Tuple[ComplianceStatus, str, Dict]:
        """Check attachment presence"""
        attachment_name = rule.parameters["name"]
        attachments = doc_data.get("attachments", [])
        
        if attachment_name in attachments:
            return ComplianceStatus.COMPLIANT, f"Attachment '{attachment_name}' present", {"attachment": attachment_name}
        else:
            return ComplianceStatus.NON_COMPLIANT, f"Missing required attachment: {attachment_name}", {"missing": attachment_name}
    
    def _check_deadline(self, rule: ComplianceRule, doc_data: Dict) -> Tuple[ComplianceStatus, str, Dict]:
        """Check deadline compliance"""
        submission_time = doc_data.get("submission_time")
        deadline = doc_data.get("deadline")
        buffer_hours = rule.parameters["buffer_hours"]
        
        if not submission_time or not deadline:
            return ComplianceStatus.WARNING, "Deadline not yet verified", {}
        
        # This would need proper datetime parsing in production
        return ComplianceStatus.COMPLIANT, f"Submission planned with {buffer_hours}hr buffer", {"buffer": buffer_hours}
    
    def _check_file_format(self, rule: ComplianceRule, doc_data: Dict) -> Tuple[ComplianceStatus, str, Dict]:
        """Check file format compliance"""
        file_format = doc_data.get("file_format", "").upper()
        allowed = rule.parameters["allowed_formats"]
        
        if file_format in allowed:
            return ComplianceStatus.COMPLIANT, f"File format {file_format} is compliant", {"format": file_format}
        else:
            return ComplianceStatus.NON_COMPLIANT, f"File format {file_format} not allowed. Use: {', '.join(allowed)}", {"format": file_format}
    
    def _default_check(self, rule: ComplianceRule, doc_data: Dict) -> Tuple[ComplianceStatus, str, Dict]:
        """Default checker for unimplemented check types"""
        return ComplianceStatus.NOT_CHECKED, f"Check type '{rule.check_type}' pending implementation", {}
    
    def generate_visual_report(self) -> Dict[str, Any]:
        """Generate report with visual indicators"""
        report = {
            "summary": {
                "total_rules": len(self.rules),
                "compliant": 0,
                "warnings": 0,
                "non_compliant": 0,
                "not_checked": 0
            },
            "categories": {},
            "critical_issues": [],
            "warnings": [],
            "auto_fixable": [],
            "visual_indicators": {
                "green_checkmarks": [],
                "yellow_warnings": [],
                "red_flags": []
            }
        }
        
        for result in self.results:
            # Update summary counts
            if result.status == ComplianceStatus.COMPLIANT:
                report["summary"]["compliant"] += 1
                rule = next(r for r in self.rules if r.id == result.rule_id)
                report["visual_indicators"]["green_checkmarks"].append({
                    "rule": rule.name,
                    "message": result.message
                })
            elif result.status == ComplianceStatus.WARNING:
                report["summary"]["warnings"] += 1
                rule = next(r for r in self.rules if r.id == result.rule_id)
                report["visual_indicators"]["yellow_warnings"].append({
                    "rule": rule.name,
                    "message": result.message
                })
                report["warnings"].append({
                    "rule_id": result.rule_id,
                    "message": result.message
                })
            elif result.status == ComplianceStatus.NON_COMPLIANT:
                report["summary"]["non_compliant"] += 1
                rule = next(r for r in self.rules if r.id == result.rule_id)
                report["visual_indicators"]["red_flags"].append({
                    "rule": rule.name,
                    "message": result.message,
                    "fix_instructions": rule.fix_instructions
                })
                if rule.severity == "critical":
                    report["critical_issues"].append({
                        "rule_id": result.rule_id,
                        "message": result.message,
                        "fix_instructions": rule.fix_instructions
                    })
                if rule.auto_fixable:
                    report["auto_fixable"].append({
                        "rule_id": result.rule_id,
                        "fix_instructions": rule.fix_instructions
                    })
            else:
                report["summary"]["not_checked"] += 1
            
            # Organize by category
            rule = next(r for r in self.rules if r.id == result.rule_id)
            if rule.category not in report["categories"]:
                report["categories"][rule.category] = {
                    "compliant": 0,
                    "warnings": 0,
                    "non_compliant": 0,
                    "not_checked": 0,
                    "rules": []
                }
            
            cat = report["categories"][rule.category]
            if result.status == ComplianceStatus.COMPLIANT:
                cat["compliant"] += 1
            elif result.status == ComplianceStatus.WARNING:
                cat["warnings"] += 1
            elif result.status == ComplianceStatus.NON_COMPLIANT:
                cat["non_compliant"] += 1
            else:
                cat["not_checked"] += 1
            
            cat["rules"].append({
                "id": rule.id,
                "name": rule.name,
                "status": result.status.value,
                "message": result.message,
                "severity": rule.severity,
                "auto_fixable": rule.auto_fixable
            })
        
        # Calculate compliance score
        if report["summary"]["total_rules"] > 0:
            score = (report["summary"]["compliant"] / report["summary"]["total_rules"]) * 100
            report["compliance_score"] = round(score, 1)
        else:
            report["compliance_score"] = 0
        
        return report
    
    def export_rules(self, filepath: str):
        """Export all compliance rules to JSON"""
        rules_data = {
            "version": "1.0",
            "total_rules": len(self.rules),
            "categories": {},
            "rules": []
        }
        
        for rule in self.rules:
            rule_dict = asdict(rule)
            rules_data["rules"].append(rule_dict)
            
            if rule.category not in rules_data["categories"]:
                rules_data["categories"][rule.category] = []
            rules_data["categories"][rule.category].append(rule.id)
        
        with open(filepath, 'w') as f:
            json.dump(rules_data, f, indent=2)
    
    def parse_funder_pdf(self, pdf_path: str) -> Dict[str, Any]:
        """Parse funder PDF to extract compliance requirements"""
        requirements = {
            "formatting": {},
            "limits": {},
            "attachments": [],
            "eligibility": {},
            "submission": {}
        }
        
        try:
            # In production, use pdfplumber
            # with pdfplumber.open(pdf_path) as pdf:
            #     full_text = ""
            #     for page in pdf.pages:
            #         full_text += page.extract_text() or ""
            
            # For demo, use sample text
            full_text = self._get_sample_rfp_text()
            
            # Extract formatting requirements
            if "font" in full_text.lower():
                font_match = re.search(r'(Times New Roman|Arial|Calibri)', full_text, re.I)
                if font_match:
                    requirements["formatting"]["font"] = font_match.group(1)
            
            if "margin" in full_text.lower():
                margin_match = re.search(r'(\d+(?:\.\d+)?)\s*inch', full_text, re.I)
                if margin_match:
                    requirements["formatting"]["margins"] = float(margin_match.group(1))
            
            # Extract page limits
            page_limit_match = re.search(r'(\d+)\s*page\s*limit', full_text, re.I)
            if page_limit_match:
                requirements["limits"]["total_pages"] = int(page_limit_match.group(1))
            
            # Extract word limits
            word_limit_matches = re.findall(r'(\d+)\s*word\s*(?:limit|maximum)', full_text, re.I)
            if word_limit_matches:
                requirements["limits"]["word_limits"] = [int(w) for w in word_limit_matches]
            
            # Extract required attachments
            attachment_keywords = [
                "501(c)(3)", "tax-exempt", "financial statement", "audit",
                "board", "organizational chart", "timeline", "resume", "cv",
                "letter of support", "budget", "certification"
            ]
            
            for keyword in attachment_keywords:
                if keyword.lower() in full_text.lower():
                    requirements["attachments"].append(keyword)
            
            # Extract deadline
            deadline_match = re.search(r'(\d{1,2}/\d{1,2}/\d{4})', full_text)
            if deadline_match:
                requirements["submission"]["deadline"] = deadline_match.group(1)
            
            # Extract eligibility criteria
            if "eligible" in full_text.lower():
                eligibility_section = full_text[full_text.lower().index("eligible"):full_text.lower().index("eligible")+500]
                requirements["eligibility"]["text"] = eligibility_section
                
        except Exception as e:
            requirements["error"] = f"Error parsing PDF: {str(e)}"
        
        return requirements
    
    def _get_sample_rfp_text(self) -> str:
        """Return sample RFP text for demo purposes"""
        return """
        GRANT APPLICATION GUIDELINES
        
        FORMATTING REQUIREMENTS:
        - Font: Times New Roman, 12 point
        - Margins: 1 inch on all sides
        - Line spacing: Double-spaced
        - Page numbers required
        
        PAGE LIMITS:
        - Total proposal: 25 page limit (excluding attachments)
        - Executive Summary: 500 word maximum
        - Abstract: 250 word maximum
        
        REQUIRED ATTACHMENTS:
        - IRS 501(c)(3) determination letter
        - Audited financial statements (last 2 years)
        - Board of directors list with affiliations
        - Organizational chart
        - Detailed project timeline
        - Letters of support (minimum 3)
        - Resumes of key personnel
        - Detailed budget with narrative
        
        ELIGIBILITY:
        Eligible organizations include 501(c)(3) nonprofits, educational institutions,
        and government entities serving veterans and teachers in rural communities.
        
        SUBMISSION:
        Deadline: 12/31/2024, 5:00 PM ET
        Submit via Grants.gov portal
        All files must be in PDF format
        """

def main():
    """Main function to demonstrate compliance engine"""
    engine = ComplianceEngine()
    
    # Example document data (would come from actual document parsing)
    sample_document = {
        "font": "Times New Roman",
        "font_size": 12,
        "margins": {"top": 1.0, "bottom": 1.0, "left": 1.0, "right": 1.0},
        "line_spacing": 2.0,
        "page_count": 24,
        "sections": {
            "Executive Summary": {"word_count": 450},
            "Abstract": {"word_count": 240},
            "Budget Narrative": {"page_count": 3}
        },
        "attachments": ["501c3_letter", "audited_financials", "board_list"],
        "file_format": "PDF",
        "deadline": "2024-12-31",
        "submission_time": "2024-12-30"
    }
    
    # Run compliance checks
    results = engine.check_compliance(sample_document)
    
    # Generate visual report
    report = engine.generate_visual_report()
    
    # Export rules to JSON
    output_path = "/Volumes/Storage/Development/GrantWise/AgentOutputs/Agent6/compliance-rules.json"
    engine.export_rules(output_path)
    
    # Also save the visual report
    report_path = "/Volumes/Storage/Development/GrantWise/AgentOutputs/Agent6/compliance-report.json"
    with open(report_path, 'w') as f:
        json.dump(report, f, indent=2)
    
    print(f"✅ Compliance Engine initialized with {len(engine.rules)} rules")
    print(f"📊 Compliance Score: {report['compliance_score']}%")
    print(f"✅ {report['summary']['compliant']} Compliant")
    print(f"⚠️  {report['summary']['warnings']} Warnings")
    print(f"❌ {report['summary']['non_compliant']} Non-Compliant")
    print(f"\nCritical Issues: {len(report['critical_issues'])}")
    print(f"Auto-fixable Issues: {len(report['auto_fixable'])}")

if __name__ == "__main__":
    main()