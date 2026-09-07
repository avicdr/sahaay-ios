//
//  OfflineProtocols.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation

/// Comprehensive, deterministic offline emergency protocols curated from standard
/// international resuscitation & first-aid guidelines (AHA, ERC, Red Cross).
/// Never depends on network connectivity.
public enum OfflineProtocols {
    /// Compatibility entry point for existing UI and AI fallback call sites.
    /// New emergency workflow code should depend on `OfflineProtocolEngine` so
    /// it can retain the complete deterministic protocol metadata.
    public static func protocolFor(emergencyType: EmergencyType, helperMode: Bool = false) -> EmergencyResponse {
        OfflineProtocolEngine.shared.makeProtocol(for: emergencyType, helperMode: helperMode).response
    }

    static func responseFor(emergencyType: EmergencyType, helperMode: Bool = false) -> EmergencyResponse {
        switch emergencyType {
        case .unconscious:
            return unconsciousProtocol(helper: helperMode)
        case .choking:
            return chokingProtocol(helper: helperMode)
        case .severeBleeding:
            return severeBleedingProtocol(helper: helperMode)
        case .breathingDifficulty:
            return breathingDifficultyProtocol(helper: helperMode)
        case .burn:
            return burnProtocol(helper: helperMode)
        case .injured:
            return injuryProtocol(helper: helperMode)
        case .seizure:
            return seizureProtocol(helper: helperMode)
        case .heatStroke:
            return heatStrokeProtocol(helper: helperMode)
        case .allergicReaction:
            return allergicReactionProtocol(helper: helperMode)
        case .fire:
            return fireProtocol(helper: helperMode)
        case .accident:
            return accidentProtocol(helper: helperMode)
        case .unsafeSituation:
            return unsafeSituationProtocol(helper: helperMode)
        case .other:
            return generalProtocol(helper: helperMode)
        }
    }
    
    // MARK: - Unconscious
    private static func unconsciousProtocol(helper: Bool) -> EmergencyResponse {
        let subject = helper ? "the person" : "yourself"
        return EmergencyResponse(
            severity: .critical,
            immediateAction: "Call emergency services immediately (112 / 911) and check for responsiveness and breathing.",
            steps: [
                EmergencyStep(
                    order: 1,
                    title: "Check Responsiveness",
                    action: "Gently tap \(subject)'s shoulders and ask loudly: 'Are you okay?'",
                    rationale: "Verifies if the person is truly unresponsive or in deep sleep.",
                    warning: "Do not shake vigorously if head or neck trauma is suspected.",
                    audioPrompt: "Gently tap their shoulders and shout: Are you okay?"
                ),
                EmergencyStep(
                    order: 2,
                    title: "Open Airway & Check Breathing",
                    action: "Tilt the head back slightly and lift the chin. Look, listen, and feel for normal chest rise for 5 to 10 seconds.",
                    rationale: "Prevents the tongue from obstructing the airway.",
                    audioPrompt: "Tilt the head back, lift the chin, and look for chest rise."
                ),
                EmergencyStep(
                    order: 3,
                    title: "Act on Breathing Status",
                    action: "If NOT breathing normally or only gasping, place hands in the center of the chest and begin firm CPR compressions (100–120 per minute). If breathing normally, roll into Recovery Position.",
                    rationale: "Maintains vital blood flow to the brain.",
                    warning: "Do NOT place pillows under the head or give food/water.",
                    audioPrompt: "If not breathing, push hard and fast in the center of the chest."
                )
            ],
            questions: [
                EmergencyQuestion(
                    question: "Is the person breathing normally?",
                    options: ["Yes, breathing normally", "No / Gasping", "I am not sure"]
                )
            ],
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: true,
            reassurance: "Take a deep breath. You are taking the right life-saving steps. Stay right here."
        )
    }
    
    // MARK: - Choking
    private static func chokingProtocol(helper: Bool) -> EmergencyResponse {
        return EmergencyResponse(
            severity: .critical,
            immediateAction: "Determine if the person can cough or speak. If airway is completely blocked, perform back blows and abdominal thrusts.",
            steps: [
                EmergencyStep(
                    order: 1,
                    title: "Encourage Coughing",
                    action: "If the person is coughing forcefully or able to speak, encourage them to keep coughing.",
                    rationale: "Spontaneous coughing is the most effective way to clear an airway obstruction.",
                    audioPrompt: "If they can cough or speak, encourage them to keep coughing."
                ),
                EmergencyStep(
                    order: 2,
                    title: "Give 5 Back Blows",
                    action: "Lean the person forward supporting their chest with one hand. Deliver 5 firm blows between the shoulder blades using the heel of your other hand.",
                    rationale: "Creates sudden vibration and pressure to dislodge the foreign object.",
                    audioPrompt: "Lean them forward and deliver 5 firm blows between the shoulder blades."
                ),
                EmergencyStep(
                    order: 3,
                    title: "Give 5 Abdominal Thrusts (Heimlich)",
                    action: "Stand behind them, wrap your arms around their waist. Place a clenched fist just above the navel, grasp with your other hand, and pull sharply inward and upward 5 times.",
                    rationale: "Forces residual lung air upward like a piston.",
                    warning: "Do not use abdominal thrusts on infants or visibly pregnant individuals—use chest thrusts instead.",
                    audioPrompt: "Make a fist above the navel and pull inward and upward."
                )
            ],
            questions: [
                EmergencyQuestion(
                    question: "Did the blockage clear after the thrusts?",
                    options: ["Yes, cleared", "No, still choking", "Person became unconscious"]
                )
            ],
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: true,
            reassurance: "Stay calm and keep alternating between 5 back blows and 5 thrusts until it clears."
        )
    }
    
    // MARK: - Severe Bleeding
    private static func severeBleedingProtocol(helper: Bool) -> EmergencyResponse {
        return EmergencyResponse(
            severity: .high,
            immediateAction: "Apply immediate, direct, firm pressure on the wound with a clean cloth or gauze.",
            steps: [
                EmergencyStep(
                    order: 1,
                    title: "Apply Direct Firm Pressure",
                    action: "Press firmly directly on the wound using a clean cloth, sterile pad, or your gloved hand.",
                    rationale: "Compresses ruptured vessels to encourage clot formation.",
                    warning: "Do NOT remove saturated cloths—add new layers on top and maintain pressure.",
                    audioPrompt: "Press down firmly and continuously on the bleeding wound."
                ),
                EmergencyStep(
                    order: 2,
                    title: "Maintain Constant Pressure & Elevate",
                    action: "Do not peek at the wound. Keep firm uninterrupted pressure. If on an arm or leg and no fracture is suspected, elevate above heart level.",
                    rationale: "Reduces arterial hydrostatic pressure at the injury site.",
                    audioPrompt: "Keep pressing firmly. Do not lift the cloth."
                ),
                EmergencyStep(
                    order: 3,
                    title: "Apply Pressure Dressing / Tourniquet",
                    action: "Secure the cloth with a tight bandage wrap. For catastrophic limb hemorrhage uncontrolled by pressure, apply a commercial tourniquet 2–3 inches above the wound (not over a joint).",
                    rationale: "Controls life-threatening arterial blood loss.",
                    warning: "Never remove an embedded object (such as glass or a knife); pack dressing around it.",
                    audioPrompt: "Wrap firmly. If bleeding does not stop on a limb, consider a tourniquet."
                )
            ],
            questions: [
                EmergencyQuestion(
                    question: "Has the bleeding slowed down with direct pressure?",
                    options: ["Yes, controlled", "No, still bleeding heavily", "Person feels faint"]
                )
            ],
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: true,
            reassurance: "You are doing great. Keep holding that direct pressure steadily until medical responders arrive."
        )
    }
    
    // MARK: - Breathing Difficulty
    private static func breathingDifficultyProtocol(helper: Bool) -> EmergencyResponse {
        return EmergencyResponse(
            severity: .high,
            immediateAction: "Help the person sit upright in a comfortable position, loosen constrictive clothing, and call emergency services if severe.",
            steps: [
                EmergencyStep(
                    order: 1,
                    title: "Sit Upright & Lean Forward",
                    action: "Help the person sit comfortably upright, leaning slightly forward with arms supported on knees or a table.",
                    rationale: "Maximizes lung expansion and eases diaphragm movement.",
                    warning: "Do NOT make the person lie flat.",
                    audioPrompt: "Sit upright, lean forward slightly, and rest your hands on your knees."
                ),
                EmergencyStep(
                    order: 2,
                    title: "Loosen Tight Clothing",
                    action: "Unbutton tight collars, loosen ties, and unbuckle belts around the chest and waist.",
                    rationale: "Eliminates physical resistance against thoracic expansion.",
                    audioPrompt: "Loosen tight shirts, collars, and belts."
                ),
                EmergencyStep(
                    order: 3,
                    title: "Assist With Prescribed Medication",
                    action: "If the person has a personal asthma inhaler or prescribed breathing medication, assist them in administering it according to their instructions.",
                    rationale: "Rapidly relaxes bronchial smooth muscles.",
                    audioPrompt: "Use prescribed inhaler if available. Breathe in slowly."
                )
            ],
            questions: [
                EmergencyQuestion(
                    question: "Are lips or fingernails turning bluish or pale?",
                    options: ["No", "Yes, bluish/pale", "Unsure"]
                )
            ],
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: true,
            reassurance: "Focus on slow, steady breaths. In through your nose, gently out through pursed lips."
        )
    }
    
    // MARK: - Burns
    private static func burnProtocol(helper: Bool) -> EmergencyResponse {
        return EmergencyResponse(
            severity: .medium,
            immediateAction: "Cool the burn immediately under cool, gentle running water for at least 10 to 20 minutes.",
            steps: [
                EmergencyStep(
                    order: 1,
                    title: "Cool With Running Water",
                    action: "Hold the burned area under cool (not freezing) running tap water for 10 to 20 continuous minutes.",
                    rationale: "Halts thermal penetration into deeper skin layers and relieves severe pain.",
                    warning: "NEVER use ice, ice water, butter, oil, toothpaste, or ointments on fresh burns.",
                    audioPrompt: "Cool the burn under gentle running tap water for at least ten minutes."
                ),
                EmergencyStep(
                    order: 2,
                    title: "Remove Jewelry & Tight Items",
                    action: "Quickly and gently remove rings, watches, bracelets, or tight clothing near the burned area before swelling starts.",
                    rationale: "Burns swell rapidly and jewelry can cut off blood circulation.",
                    audioPrompt: "Gently take off rings, watches, or tight clothes before swelling begins."
                ),
                EmergencyStep(
                    order: 3,
                    title: "Cover Loosely With Clean Wrap",
                    action: "Cover the burn loosely with clean plastic cling wrap or a sterile non-stick bandage. Keep the person warm.",
                    rationale: "Shields exposed nerve endings from air and prevents contamination.",
                    warning: "Do not pop or puncture blisters.",
                    audioPrompt: "Cover loosely with clean non-stick dressing or plastic wrap."
                )
            ],
            questions: [
                EmergencyQuestion(
                    question: "Is the burn larger than the person's palm, on the face, hands, or chemical/electrical?",
                    options: ["Yes, large/critical area", "No, small localized burn", "Chemical/Electrical"]
                )
            ],
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: false,
            reassurance: "You did the right thing cooling the burn early. Keep it clean and protected."
        )
    }
    
    // MARK: - Seizure
    private static func seizureProtocol(helper: Bool) -> EmergencyResponse {
        return EmergencyResponse(
            severity: .high,
            immediateAction: "Protect the person from injury: clear hard objects away and cushion their head. Do not restrain them.",
            steps: [
                EmergencyStep(
                    order: 1,
                    title: "Clear Surrounding Hazards",
                    action: "Move hard, sharp, or hot objects away from the person. Place a folded jacket or soft pillow under their head.",
                    rationale: "Prevents traumatic head and limb injuries during uncontrolled muscle contractions.",
                    warning: "NEVER put anything in their mouth, and never hold or pin them down.",
                    audioPrompt: "Move sharp objects away and place something soft under their head."
                ),
                EmergencyStep(
                    order: 2,
                    title: "Time the Seizure",
                    action: "Note the exact time the seizure started. If it lasts longer than 5 minutes or repeats, call 112 immediately.",
                    rationale: "Prolonged seizures (status epilepticus) require urgent medical intervention.",
                    audioPrompt: "Keep track of how long the seizure lasts."
                ),
                EmergencyStep(
                    order: 3,
                    title: "Roll to Recovery Position After Convulsions",
                    action: "Once the shaking stops and muscles relax, gently roll the person onto their side (recovery position) and tilt head back to keep airway clear.",
                    rationale: "Allows saliva and vomit to drain naturally without obstructing breathing.",
                    audioPrompt: "When shaking stops, turn them onto their side."
                )
            ],
            questions: [
                EmergencyQuestion(
                    question: "Has the seizure lasted more than 5 minutes?",
                    options: ["Yes, over 5 minutes", "No, under 5 minutes", "Just started"]
                )
            ],
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: true,
            reassurance: "Stay close by their side. Speak in a calm, soothing voice as they slowly regain awareness."
        )
    }
    
    // MARK: - Allergic Reaction
    private static func allergicReactionProtocol(helper: Bool) -> EmergencyResponse {
        return EmergencyResponse(
            severity: .critical,
            immediateAction: "If the person has an Epinephrine Auto-Injector (EpiPen), administer it immediately into the outer mid-thigh.",
            steps: [
                EmergencyStep(
                    order: 1,
                    title: "Administer Auto-Injector (EpiPen)",
                    action: "Firmly press the auto-injector into the outer middle thigh until it clicks. Hold firmly in place for 3 to 10 seconds (as per device instructions).",
                    rationale: "Epinephrine rapidly reverses severe airway swelling and circulatory collapse.",
                    audioPrompt: "Push the EpiPen firmly into the outer thigh and hold for several seconds."
                ),
                EmergencyStep(
                    order: 2,
                    title: "Call Emergency Services (112 / 911)",
                    action: "Call emergency services immediately and inform them of a suspected anaphylactic emergency.",
                    rationale: "Secondary biphasic allergic reactions can occur even after adrenaline.",
                    audioPrompt: "Call emergency services now and state anaphylaxis."
                ),
                EmergencyStep(
                    order: 3,
                    title: "Position Comfortably",
                    action: "Keep the person lying flat with legs slightly elevated. If breathing is difficult, allow them to sit up slightly.",
                    rationale: "Maintains central blood pressure.",
                    warning: "Do not make them suddenly stand or walk.",
                    audioPrompt: "Keep them lying flat with legs raised unless breathing is hard."
                )
            ],
            questions: [
                EmergencyQuestion(
                    question: "Was an EpiPen administered?",
                    options: ["Yes, administered", "No EpiPen available", "Unsure how to use"]
                )
            ],
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: true,
            reassurance: "You acted quickly. Keep monitoring their breathing closely until paramedics arrive."
        )
    }
    
    // MARK: - Heat Stroke
    private static func heatStrokeProtocol(helper: Bool) -> EmergencyResponse {
        return EmergencyResponse(
            severity: .high,
            immediateAction: "Move the person immediately to a cool, shaded, or air-conditioned area and begin rapid cooling.",
            steps: [
                EmergencyStep(
                    order: 1,
                    title: "Move to Cool Environment",
                    action: "Get the person out of direct sunlight and heat into an air-conditioned room or deep shade.",
                    rationale: "Halts external heat absorption.",
                    audioPrompt: "Move immediately out of the heat into shade or air conditioning."
                ),
                EmergencyStep(
                    order: 2,
                    title: "Active External Cooling",
                    action: "Loosen clothing, apply cold wet cloths or ice packs wrapped in towels to the neck, armpits, and groin. Fan them continuously.",
                    rationale: "Rapidly lowers dangerously high core body temperature.",
                    audioPrompt: "Apply cool wet cloths to neck and armpits, and fan vigorously."
                ),
                EmergencyStep(
                    order: 3,
                    title: "Hydration Precautions",
                    action: "If fully alert and conscious, provide small sips of cool water or electrolyte drink. If confused or vomiting, do NOT give fluids.",
                    rationale: "Prevents fluid aspiration in altered mental states.",
                    audioPrompt: "Give small sips of water only if fully awake."
                )
            ],
            questions: [
                EmergencyQuestion(
                    question: "Is the person confused, dizzy, or unable to sweat?",
                    options: ["Yes, confused/hot dry skin", "No, sweating heavily", "Unconscious"]
                )
            ],
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: false,
            reassurance: "Cooling down is working. Stay rested and avoid any exertion."
        )
    }
    
    // MARK: - Electric Shock
    private static func electricShockProtocol(helper: Bool) -> EmergencyResponse {
        return EmergencyResponse(
            severity: .critical,
            immediateAction: "DO NOT TOUCH the person until the electrical source is turned off or disconnected.",
            steps: [
                EmergencyStep(
                    order: 1,
                    title: "Ensure Scene Safety (Cut Power)",
                    action: "Do not touch the victim. Turn off the main circuit breaker or unplug the appliance immediately.",
                    rationale: "Protects the rescuer from becoming part of the electrical circuit.",
                    warning: "Never touch a victim who is still in contact with an active power source.",
                    audioPrompt: "Do not touch them. Turn off the main power switch or circuit breaker first."
                ),
                EmergencyStep(
                    order: 2,
                    title: "Separate With Non-Conductive Object",
                    action: "If power cannot be cut, push the source away using dry wood, PVC pipe, or broom handle. Stand on dry insulating material.",
                    rationale: "Non-conductive materials prevent electric current conduction.",
                    audioPrompt: "Use dry wood or plastic to separate the wire if power is stuck."
                ),
                EmergencyStep(
                    order: 3,
                    title: "Assess Breathing & Pulse",
                    action: "Once safely separated, check for breathing. If unresponsive and not breathing, begin CPR immediately.",
                    rationale: "Electric shocks can trigger ventricular fibrillation / cardiac arrest.",
                    audioPrompt: "Check responsiveness and start chest compressions if not breathing."
                )
            ],
            questions: [
                EmergencyQuestion(
                    question: "Is the electrical source safely disconnected?",
                    options: ["Yes, power is off", "No, still live", "Unsure"]
                )
            ],
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: true,
            reassurance: "Scene safety is paramount. Keep yourself safe while helping."
        )
    }
    
    // MARK: - Drowning
    private static func drowningProtocol(helper: Bool) -> EmergencyResponse {
        return EmergencyResponse(
            severity: .critical,
            immediateAction: "Remove person from water safely without endangering yourself. Check breathing and start rescue breaths & CPR.",
            steps: [
                EmergencyStep(
                    order: 1,
                    title: "Safe Removal From Water",
                    action: "Pull the person out of water onto a flat, stable surface while keeping head and neck aligned.",
                    rationale: "Enables immediate resuscitation on a firm base.",
                    audioPrompt: "Bring them to a flat dry surface immediately."
                ),
                EmergencyStep(
                    order: 2,
                    title: "Give 5 Initial Rescue Breaths",
                    action: "Open the airway (head tilt, chin lift) and deliver 5 slow rescue breaths into the mouth while pinching the nose.",
                    rationale: "In drowning cardiac arrest, hypoxia is primary; initial ventilations replenish oxygen.",
                    audioPrompt: "Tilt head back, pinch nose, and deliver 5 rescue breaths."
                ),
                EmergencyStep(
                    order: 3,
                    title: "Continue 30:2 CPR Cycles",
                    action: "Perform 30 firm chest compressions followed by 2 rescue breaths. Repeat continuously until help arrives or the person recovers.",
                    rationale: "Circulates newly oxygenated blood to the brain.",
                    audioPrompt: "Perform 30 chest compressions, then 2 breaths. Keep going."
                )
            ],
            questions: [
                EmergencyQuestion(
                    question: "Is the person coughing or starting to breathe?",
                    options: ["Yes, coughing up water", "No, still unresponsive", "Unsure"]
                )
            ],
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: true,
            reassurance: "Keep pushing hard and fast. Every compression is saving brain tissue."
        )
    }
    
    // MARK: - Injury / Fracture
    private static func injuryProtocol(helper: Bool) -> EmergencyResponse {
        return EmergencyResponse(
            severity: .medium,
            immediateAction: "Immobilize the injured limb in the position found, avoid movement, and apply a wrapped cold pack.",
            steps: [
                EmergencyStep(
                    order: 1,
                    title: "Immobilize the Injured Area",
                    action: "Support the injured bone or joint above and below the injury site. Keep it as still as possible.",
                    rationale: "Prevents bone fragments from damaging nerves, muscles, and blood vessels.",
                    warning: "NEVER attempt to straighten, push back, or realign an abnormally bent bone.",
                    audioPrompt: "Keep the injured limb completely still in the position you found it."
                ),
                EmergencyStep(
                    order: 2,
                    title: "Apply Cold Compress",
                    action: "Place an ice pack or bag of frozen vegetables wrapped in a cloth over the injured area for 15–20 minutes.",
                    rationale: "Decreases local internal bleeding, swelling, and pain.",
                    warning: "Never place bare ice directly onto bare skin.",
                    audioPrompt: "Apply ice wrapped in a towel for fifteen minutes."
                ),
                EmergencyStep(
                    order: 3,
                    title: "Support With Sling or Splint",
                    action: "Support the limb with a folded jacket, pillow, or triangular bandage until medical evaluation.",
                    rationale: "Maintains stability during transport.",
                    audioPrompt: "Support the arm or leg gently with a soft folded cloth."
                )
            ],
            questions: [
                EmergencyQuestion(
                    question: "Is bone protruding through the skin or is numbness present?",
                    options: ["Yes, bone visible/numb", "No open wound", "Severe swelling"]
                )
            ],
            shouldCallEmergencyServices: false,
            shouldNotifyTrustedContacts: true,
            reassurance: "Rest the limb. Keep it supported and comfortable."
        )
    }
    
    // MARK: - Fire
    private static func fireProtocol(helper: Bool) -> EmergencyResponse {
        return EmergencyResponse(
            severity: .critical,
            immediateAction: "Evacuate immediately. Stay low beneath smoke, feel doors before opening, and do NOT use elevators.",
            steps: [
                EmergencyStep(
                    order: 1,
                    title: "Crawl Low Under Smoke",
                    action: "Drop to your hands and knees where air is cleaner and cooler. Cover nose and mouth with a damp cloth if readily available.",
                    rationale: "Toxic smoke and superheated air rise toward the ceiling.",
                    audioPrompt: "Get down low under the smoke and move toward the nearest exit."
                ),
                EmergencyStep(
                    order: 2,
                    title: "Check Closed Doors for Heat",
                    action: "Touch closed doors with the back of your hand before turning the knob. If hot to touch, do NOT open—find an alternate escape route.",
                    rationale: "A hot door indicates active fire immediately on the other side.",
                    audioPrompt: "Feel doors with the back of your hand before opening."
                ),
                EmergencyStep(
                    order: 3,
                    title: "Evacuate & Call 101 / 112 / 911",
                    action: "Exit the building immediately using stairs. Once outside in a safe assembly point, call emergency fire services.",
                    rationale: "Never re-enter a burning structure for personal belongings.",
                    warning: "Do NOT use elevators during a fire.",
                    audioPrompt: "Get outside safely and call fire services immediately."
                )
            ],
            questions: [
                EmergencyQuestion(
                    question: "Are you and others safely outside the structure?",
                    options: ["Yes, safely outside", "Trapped in a room", "Evacuating now"]
                )
            ],
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: true,
            reassurance: "Focus purely on exiting safely. Property can be replaced; your life is precious."
        )
    }
    
    // MARK: - Accident / Crash
    private static func accidentProtocol(helper: Bool) -> EmergencyResponse {
        return EmergencyResponse(
            severity: .high,
            immediateAction: "Ensure scene safety: turn on vehicle hazards, check for traffic, and do not move injured victims unless immediate danger exists.",
            steps: [
                EmergencyStep(
                    order: 1,
                    title: "Ensure Scene Safety",
                    action: "Turn on hazard warning lights, set warning triangles if safe, and watch for oncoming traffic.",
                    rationale: "Prevents secondary collisions.",
                    audioPrompt: "Turn on hazard lights and ensure you are safe from moving traffic."
                ),
                EmergencyStep(
                    order: 2,
                    title: "Call Emergency Services (112)",
                    action: "Call 112 / emergency dispatch. Report the exact location, number of vehicles, and count of injured individuals.",
                    rationale: "Dispatches police, fire rescue, and ambulances simultaneously.",
                    audioPrompt: "Call 112 with exact location and number of injured."
                ),
                EmergencyStep(
                    order: 3,
                    title: "Do Not Move Injured Unless Fire/Explosion Risk",
                    action: "Keep injured passengers calm and still inside vehicles. Do not remove motorcycle helmets unless airway is blocked.",
                    rationale: "Spinal injuries can be worsened by moving victims.",
                    audioPrompt: "Keep passengers still. Do not move anyone unless there is fire."
                )
            ],
            questions: [
                EmergencyQuestion(
                    question: "Is there vehicle smoke, fuel leakage, or immediate fire risk?",
                    options: ["Yes, smoke/fuel leak", "No immediate fire risk", "Unsure"]
                )
            ],
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: true,
            reassurance: "Stay calm and keep everyone still while emergency vehicles are dispatched."
        )
    }
    
    // MARK: - Unsafe Situation
    private static func unsafeSituationProtocol(helper: Bool) -> EmergencyResponse {
        return EmergencyResponse(
            severity: .high,
            immediateAction: "Move immediately toward a populated, well-lit public area. Share your live location and call for assistance.",
            steps: [
                EmergencyStep(
                    order: 1,
                    title: "Move to Populated Public Area",
                    action: "Head into an open store, restaurant, metro station, or crowded area.",
                    rationale: "Witnesses and security reduce exposure to threats.",
                    audioPrompt: "Walk briskly toward open stores or a crowded public area."
                ),
                EmergencyStep(
                    order: 2,
                    title: "Trigger Live Location & Trusted Circle",
                    action: "Send an immediate live location alert to your emergency contacts.",
                    rationale: "Ensures people who care about you know exactly where you are.",
                    audioPrompt: "Live location alert sent to your trusted circle."
                ),
                EmergencyStep(
                    order: 3,
                    title: "Dial Police (112 / 100 / 911)",
                    action: "If you feel followed or actively threatened, dial police immediately and remain in the public establishment.",
                    rationale: "Police dispatch can intercept or meet you at the public venue.",
                    audioPrompt: "Call police immediately and stay inside the store."
                )
            ],
            questions: [],
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: true,
            reassurance: "Stay inside the safe venue. Sahaay is keeping your location updated."
        )
    }
    
    // MARK: - General Fallback
    private static func generalProtocol(helper: Bool) -> EmergencyResponse {
        return EmergencyResponse(
            severity: .medium,
            immediateAction: "Assess the situation carefully, stay calm, and verify if anyone needs emergency medical or police assistance.",
            steps: [
                EmergencyStep(
                    order: 1,
                    title: "Assess Scene Safety",
                    action: "Take a 3-second look around to ensure there is no ongoing danger (traffic, fire, wires, aggression).",
                    rationale: "Safety of the responder is paramount.",
                    audioPrompt: "Look around and ensure the area is safe."
                ),
                EmergencyStep(
                    order: 2,
                    title: "Check Responsiveness & Breathing",
                    action: "Ask the person clearly if they need help and check if they are breathing comfortably.",
                    rationale: "Determines if immediate emergency escalation is needed.",
                    audioPrompt: "Check if they can respond and are breathing normally."
                ),
                EmergencyStep(
                    order: 3,
                    title: "Contact Emergency Services or Trusted Circle",
                    action: "If symptoms are concerning, dial 112 or notify trusted contacts with your current location.",
                    rationale: "Brings assistance quickly before condition worsens.",
                    audioPrompt: "Call 112 or notify your emergency contacts."
                )
            ],
            questions: [
                EmergencyQuestion(
                    question: "Is emergency medical assistance required?",
                    options: ["Yes, need ambulance", "No, manageable", "Need police assistance"]
                )
            ],
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: true,
            reassurance: "Sahaay is here with you. Take one clear step at a time."
        )
    }
}

// Helper extension for matching
extension EmergencyType {
    public static var fracture: EmergencyType { .injured }
    public static var electricShock: EmergencyType { .other }
    public static var drowning: EmergencyType { .other }
}
