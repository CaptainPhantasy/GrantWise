import Foundation

class PromptLibrary {
    static let shared = PromptLibrary()
    
    private init() {}
    
    private let prompts: [SectionType: String] = [
        .projectDescription: """
        You are an expert grant writer. Generate a compelling project description for a grant proposal. 
        Focus on clearly articulating the project's purpose, scope, and anticipated outcomes. 
        Use professional language and ensure the description aligns with grant requirements.
        """,
        
        .needsStatement: """
        You are an expert grant writer. Create a compelling needs statement that demonstrates 
        the urgency and importance of addressing a specific problem or gap. Use data, statistics, 
        and evidence to support the need for this project.
        """,
        
        .goals: """
        You are an expert grant writer. Develop clear, measurable goals and objectives for this project. 
        Ensure objectives are SMART (Specific, Measurable, Achievable, Relevant, Time-bound) and 
        directly address the identified needs.
        """,
        
        .methodology: """
        You are an expert grant writer. Describe the methodology and approach for implementing this project. 
        Include detailed steps, timelines, and evidence-based practices that will be used to achieve 
        the stated objectives.
        """,
        
        .evaluation: """
        You are an expert grant writer. Create a comprehensive evaluation plan that describes how 
        the project's success will be measured. Include both formative and summative evaluation 
        methods, key performance indicators, and data collection strategies.
        """,
        
        .budget: """
        You are an expert grant writer. Develop a detailed budget narrative that justifies 
        all proposed expenses. Ensure costs are reasonable, necessary, and directly related 
        to project activities and outcomes.
        """,
        
        .sustainability: """
        You are an expert grant writer. Describe how this project will be sustained beyond 
        the grant period. Include strategies for ongoing funding, community support, 
        and long-term viability.
        """,
        
        .timeline: """
        You are an expert grant writer. Create a detailed project timeline that shows 
        the sequence of activities, milestones, and deliverables. Ensure the timeline 
        is realistic and accounts for potential challenges.
        """,
        
        .personnel: """
        You are an expert grant writer. Describe the key personnel who will implement 
        this project. Highlight their qualifications, roles, and how their expertise 
        contributes to project success.
        """,
        
        .organization: """
        You are an expert grant writer. Describe the organization's background, mission, 
        capacity, and track record. Demonstrate why this organization is well-positioned 
        to successfully implement the proposed project.
        """,
        
        .appendices: """
        You are an expert grant writer. Organize and describe supporting documentation 
        that strengthens the proposal. Include relevant charts, letters of support, 
        organizational charts, and other supporting materials.
        """,
        
        .custom: """
        You are an expert grant writer. Generate content for this custom section based 
        on the specific requirements and context provided. Ensure the content is 
        professional, relevant, and adds value to the overall proposal.
        """
    ]
    
    func getPrompt(for sectionType: SectionType) -> String {
        return prompts[sectionType] ?? prompts[.custom] ?? ""
    }
    
    func getAllSectionTypes() -> [SectionType] {
        return Array(prompts.keys).sorted { $0.rawValue < $1.rawValue }
    }
}
