/// Medicine names come from the NHS Business Services Authority's BNF codes (November 2026) and RxNorm.
/// Well-known Indian brands come from junioralive's Indian Medicine Dataset (MIT). Brands start with a capital letter.
/// General words come from the SPECIALIST Lexicon (2027) and MeSH (2026), both by the U.S. National Library of Medicine, cut down to common ones in British spelling.
enum MedicalWords {
    static var general: [String] {
        """
        abdominoperineal ablation abscess absorptiometry accessorius acetabular acetabulum acetyltransferase achalasia acidaemia acidosis aciduria acinar
        Acinetobacter acromegaly acute acyltransferase adenocarcinoma adenoidectomy adenomyosis adiadochokinesia adrenal adrenocortical aeruginosa aesthetic
        aetiology afebrile agammaglobulinaemia agoraphobia akinetic alanine albumin albuminuria aldolase aldosterone alkalosis allodynia alopecia alveolar
        amblyopia ameloblastic amenorrhoea aminoglycoside aminotransferase amniocentesis ampullary amputation amylase amyloidosis anaemia anaesthesia
        anaesthetic anaesthetised analgesia analgesic anaphylactic anaphylaxis anaplastic anastomosis anechoic aneurysm angina angioedema angiogram
        angiography angiomatous angiopathy angioplasty anhedonia anisocoria ankylosing annuloplasty anorectal anorexia anosmia antenatal anterior
        anterolateral anteromedial anteroposterior antibiotic antibiotics antibodies antibody anticoagulant anticoagulation anticonvulsant antidepressant
        antiemetic antiepileptic antifungal antigen antiglobulin antihistamine antihypertensive antinuclear antiphospholipid antiplatelet antipsychotic
        antipyretic antispasmodic antiviral antral anuria anxiety aorta aortic aortocoronary aphasia aphasic apnoea apolipoprotein appendiceal appendicectomy
        appendicitis apraxia apraxic aquaporin arbuscular arcus areata areflexia arrhythmia arrhythmogenic arteria arterial arteriovenous arteritis arthralgia
        arthritis arthrocentesis arthrodesis arthrography arthropathy arthroplasty arthroscopic arthroscopy articulatio arylsulphatase asbestosis ascites
        aspartate Aspergillus asterixis asthma astigmatism astrocytoma asymptomatic ataxia atelectasis atherectomy atherosclerosis athetosis atlantoaxial
        atrial atrio atrophic atrophy aureus auscultation autism autoimmune autoinflammatory axilla azoospermia bacteraemia bacteriuria balanitis bancroftian
        baroreflex basolateral basophil benign benzodiazepine benzodiazepines bibasal bicarbonate bifemoral bigeminy biguanide bilateral biliary bilirubin
        bioartificial biopsy bipolar bisphosphate bitemporal biventricular bladder blepharitis brachial brachioradialis bradycardia bradycardic bradykinesia
        bradykinetic bradypnoea bronchial bronchiectasis bronchiolitis bronchitis bronchoalveolar bronchodilator bronchogram bronchophony bronchopulmonary
        bronchoscopic bronchoscopy bronchus brucellosis buffy bulbar bulbus bullosa bullous bursitis cachectic cachexia caecum caeruleus caesarean calcaneal
        calcaneus calcification calcium Campylobacter Candida candidiasis capitatum capsula capsulitis carbamoyl carbamyl carbuncle carcinoma cardiogenic
        cardiolipin cardiology cardiomegaly cardiomyopathy cardioplegia cardiothoracic cardioversion cardioverter carinatum carotid carpal caspase cataract
        catatonia catatonic cathepsin catheter catheterisation cauda caudatus caval cavitation cellulitis cephalosporin cephalosporins cerebellar cerebellum
        cerebral cerebri cerebrospinal cerebrovascular cervical cervicitis cervix chalazion cheilitis chemoradiotherapy chemotherapy chiasmatic chikungunya
        Chlamydia chloride cholangiocarcinoma cholangiopancreatography cholangitis cholecystectomy cholecystitis choledochal choledocholithiasis
        cholelithiasis cholestasis cholestatic cholesteatoma cholesteryl chondrocalcinosis chondrodysplasia chorda chorea chorionic chromaffin chronic
        circovirus circumcision cirrhosis cisterna cisternography clathrin claudication clavicle clonus Clostridioides coagulopathy coccyx cochlear coeliac
        coeruleus cogwheel coinfection colectomy colitis colonisation colonoscopy colorectal colostomy colposcopic colposcopy colposuspension comitant
        commissura comorbidities compacta complement compulsive computed congenital conjunctival conjunctivitis consolidation constipation contagiosum
        contraindicated contrast cornea corneal cornu coronary cortical corticomedullary corticospinal corticosteroid corticosteroids cortisol costochondral
        costochondritis costophrenic costovertebral coxsackie craniectomy craniofacial craniotomy creatine creatinine crepitations crepitus cricoarytenoid
        cricothyroid cruciate cryoelectron Cryptococcus cryptorchidism culture cyanosed cyanosis cystadenoma cystatin cystica cystitis cystoscopy cystostomy
        cytology cytomegalovirus cytometry cytopenia debridement decidua deferens defibrillator deficiency degenerative dehydrogenase delirium delusional
        dementia demyelinating demyelination dengue densitometry dentata dentatus depressive dermatitis dermatology dermatome dermatomes desmoplastic dextro
        diabetes dialysis diaphyseal diarrhoea diarrhoeal diastolic differential difficile dioxygenase diphosphatase diphtheria diplopia discectomy
        dislocation dismutase dispar dissection distal diuretic diverticulitis diverticulosis dodecyl dorsiflexion dorsomedial downgoing duodenal duodenitis
        duodenostomy duodenum dysaesthesia dysarthria dysarthric dysdiadochokinesia dyskinesia dyslexia dyslipidaemia dysmenorrhoea dysmetria dyspareunia
        dyspepsia dysphagia dysphasia dysphasic dysphonia dysphoric dysplasia dysplastic dyspnoea dyspnoeic dyspraxia dysregulation dyssynergia dystonia
        dysuria ecchymosis echocardiogram echocardiography echogenic echolalia echopraxia eclampsia ectasia ectopia ectopic eczema effusion egophony ejection
        elastica elastography electrocardiogram electroencephalogram electrogram electrolyte electrolytes electromyography electrophoresis electrospray
        embolisation embolism eminentia emphysema empyema encephalitis encephalopathy endarterectomy endocardial endocarditis endocrinology endolymphatic
        endometrial endometrioid endometriosis endometrium endoscopic endoscopy endothelioma endovascular enhancement enterochromaffin Enterococcus
        enterostomy entorhinal eosinophil eosinophilia epicardial epicondylitis epidemiologic epididymitis epigastric epiglottitis epilepsy epileptiform
        epimerase episiotomy epistaxis epithelioid epithelioma equina eructation erythema erythematosus erythematous erythro erythrocyte erythroderma
        erythroleukaemia erythropoietin Escherichia ethmoid euthymic eversion exacerbation excision exertional exome exophthalmos externa extracranial
        extrahepatic extraocular extrapyramidal faecal fasciculation fasciculations fasciculus fasciitis febrile femoral femoro femur ferritin fertilisation
        festinant festination fibre fibrillation fibrinogen fibroadenoma fibroid fibromyalgia fibrosis fibula fibular filtration fimbria fissure fistula
        fixation flowmetry fluoroquinolone flutter foetal foetus follicle folliculitis foraminotomy fraction fracture frontal fundoplication fundoscopy fundus
        furuncle gadolinium galactorrhoea galactosaemia gastrectomy gastric gastritis gastrocnemius gastroenteritis gastroenterology gastroepiploic
        gastrointestinal gastroplasty gastroscopy gastrostomy gestational gingivitis glaucoma glioblastoma glioma globus glomerular glomerulonephritis
        glomerulopathy glomus glossitis glucan glucosidase glucosyl glucuronidase gluteal glycosuria glycosylation goitre gonadotropin gonorrhoea
        granulomatosis granulosa gravidarum gravis gynaecologic gynaecological gynaecology gynaecomastia habenular haemagglutination haemangioendothelioma
        haemangioma haematemesis haematochezia haematocrit haematologic haematological haematology haematoma haematopoietic haematoporphyrin haematuria
        haemochromatosis haemodialysis haemodynamic haemofiltration haemoglobin haemoglobinuria haemogram haemolytic haemophagocytic haemophilia Haemophilus
        haemoptysis haemorrhage haemorrhagic haemorrhagica haemorrhoid haemorrhoidectomy haemorrhoids haemostatic haemothorax haemotympanum halitosis
        hallucinations hallux hamartoma hamstring Helicobacter hemianopia hemicolectomy hemiparesis hemiplegia hemiplegic hemisensory hemithorax heparan
        hepatectomy hepatic hepatitis hepato hepatobiliary hepatocellular hepatomegaly hepatorenal hepatosplenomegaly hereditary hernia herpes heterochromic
        heterogeneous heteronuclear heterotopic hidradenitis hilar hippocampal hirsutism histiocytic histopathology homogeneous homonymous horsesickness
        hospitalisation humeral humerus hybridisation hydrocele hydrocephalus hydronephrosis hydroxylase hyperactivity hyperaemia hyperaesthesia hyperalgesia
        hyperbilirubinaemia hypercalcaemia hypercapnia hypercapnic hypercholesterolaemia hyperdense hyperechoic hyperemesis hyperglycaemia hyperglycaemic
        hyperhidrosis hyperimmunoglobulin hyperintense hyperkalaemia hyperkeratosis hyperlipidaemia hyperlipoproteinaemia hypermetropia hypermobility
        hypernatraemia hyperosmolar hyperparathyroidism hyperpigmentation hyperplasia hyperplastic hyperprolactinaemia hyperreflexia hyperresonant
        hypersensitivity hypertension hyperthyroidism hypertonia hypertonic hypertriglyceridaemia hypertrophic hypertrophy hyperuricaemia hypocalcaemia
        hypochondrium hypodense hypoechoic hypogammaglobulinaemia hypoglossal hypoglycaemia hypogonadism hypointense hypokalaemia hypomagnesaemia
        hyponatraemia hypoparathyroidism hypophosphataemia hypophosphataemic hypophysial hypopituitarism hypoplasia hypoplastic hyporeflexia hypotension
        hypotensive hypothalamus hypothenar hypothyroidism hypotonia hypoxaemia hypoxia hysterectomy hysterosalpingography hysteroscopy iatrogenic ichthyosis
        ictal icterus idiopathic ileal ileocaecal ileostomy ileum ileus iliac immobilisation immunisation immunoblastic immunoblot immunoglobulin
        immunoprecipitation immunosuppressant immunosuppressive immunotherapy impetigo incontinence infarct infarction infection infertility infiltrate
        infiltrates inflammation inflammatory influenzae infraclavicular infraspinatus inguinal inotrope insomnia insulinoma interatrial intermedius
        intermittent interna interphalangeal interpositus interstitial intertrigo intima intolerance intraabdominal intraarterial intracardiac intracerebral
        intracranial intradermal intraductal intragastric intrahepatic intramuscular intraocular intraoperative intraperitoneal intrathecal intrathoracic
        intrauterine intravenous intraventricular intravesical intravitreal intubation intussusception inversion ionisation iridotomy iritis ischaemia
        ischaemic isoechoic isthmic jaundice jaundiced jejunal jejunostomy jejunum jugular keratitis keratoacanthoma keratoderma keratoplasty keratosis
        kernicterus ketoacid ketoacidosis ketoglutarate ketonuria kinase Klebsiella koilonychia kyphoplasty kyphosis labyrinthitis lagophthalmos lamin
        laminectomy laminotomy laparoscopic laparoscopy laparotomy laryngeal laryngectomy laryngitis lateral laxative Legionella leiomyoma lemniscus
        leptospirosis lesion lethargy leucocyte leucocytosis leucodystrophy leucoencephalopathy leucopenia leucorrhoea leukaemia leukaemic leukomalacia
        leukonychia levator lichen lichenification lichenoid ligament ligamentum limbal limitans lipase lipoprotein liposomal lissencephaly lithotomy
        lithotripsy livedo lobectomy lobulated lobus localisation locoregional longissimus lordosis lucency lumbar lumbosacral lumpectomy lupus luteinising
        luxatio lymphadenectomy lymphadenitis lymphadenopathy lymphangitis lymphatic lymphocyte lymphocytosis lymphoma lymphopenia lymphoproliferative
        lymphosarcoma lymphotropic macrolide macular maculopapular maculopathy magnesium magnetic magnetisation magnocellular magnus malaise malar malaria
        maligna malignancy malignant malleolus mammogram mammographic mandibular mannosidase masseteric mastectomy mastitis mastoid mastoidectomy maxillary
        measles media medial mediastinal mediastinum medullary megacolon melaena melanocytic melanoma melasma mellitus membrana membrane meningioma meningitis
        meniscal meniscus menopause menorrhagia merozoite mesangial mesenteric mesentery mesial mesocolon mesothelioma metacarpal metaphyseal metaplasia
        metastases metastasis metastatic metatarsal metrorrhagia microalbuminuria microcalcification microelectrode microparticle microsatellite microspora
        microvessel midsystolic migraine miliaria miliary miosis miscarriage mitral mobilisation molluscum monocyte monocytic morphea mucinous mucocutaneous
        multicystic multidetector multidisciplinary multidrug multiforme multilocular multilocus multiple multipotent multislice mumps musculus mutism myalgia
        myasthenia myasthenic Mycoplasma mydriasis myelocytic myelodysplastic myelogenous myeloma myelopathic myelopathy myeloproliferative myoblast
        myocardial myocarditis myocardium myoclonic myoclonus myocyte myomectomy myometrium myopathic myopia myositis myotomy myxoedema myxoid naevi naevus
        narcolepsy nasopharyngeal nebuliser necrosis necrotic necrotising Neisseria neoadjuvant neoformans neonatal neoplasm neoplastic neovascular
        neovascularisation nephrectomy nephritis nephrocalcinosis nephrogenic nephrolithiasis nephrology nephropathy nephrosclerosis nephrostomy nephrotic
        nervus neuralgia neurite neuro neurocognitive neurodevelopmental neuroectodermal neurofilament neurology neuron neuropathic neuropathy neurosecretory
        neurovascular neutralisation neutropenia neutrophil neutrophils nigra nigricans nocturia nodosa nodular nonketotic nonsmall noradrenergic normoblast
        normotensive norovirus nystagmus obesity obsessive obstetrics obstruction obstructive obtunded occipital occlusion occlusive oculocutaneous
        oculofacial odontogenic odynophagia oedema oedematous oesophageal oesophagectomy oesophagitis oesophagogastroduodenoscopy oesophagus oestradiol
        oestrogen oestrus oligohydramnios oligomenorrhoea oligospermia oliguria omental omentum oncology onychodysplasia onychomycosis oophorectomy
        opacification opacity ophthalmology ophthalmopathy ophthalmoplegia opioid optic orchitis organisation organisational organomegaly orofaciodigital
        oropharyngeal orthopaedics orthopnoea osteoarthritis osteoarthropathy osteodystrophy osteomyelitis osteopenia osteophyte osteoporosis osteosynthesis
        osteotomy ostium otalgia otitis otoacoustic otolaryngology otorrhoea ovarian oxido oxidoreductase pacemaker paediatric paediatrics pallidal pallidum
        pallor palmoplantar palpation palpitations pancreatic pancreatitis pancytopenia pansystolic papilloedema papilloedematous papule papulosa
        papulosquamous parabrachial paracentesis paraesthesia paraesthesiae paralysis paraneoplastic paranoid paraparesis paraplegia paraplegic parathyroid
        parathyroidectomy parenchyma parenchymal paresis paresthesiae parietal parkinsonian parkinsonism parotid partum patella patellar patellofemoral
        patency pathology pathophysiology pedunculata pedunculus pemphigoid pemphigus penicillin percussion percutaneous perforation periapical periaqueductal
        pericardial pericarditis pericardium perihilar perinatal perineal perineum periodontitis perioperative peritoneal peritonitis periumbilical
        periventricular perseveration persistent pertussis petechiae phacoemulsification phalangeal phalanx pharyngeal pharyngitis phenylketonuria phimosis
        phlebitis phonophobia phosphatase phosphate phosphatidylinositol phosphoribosyl phosphoribosyltransferase photophobia physiotherapy pigmentosum pilus
        pituitary pityriasis placenta plantar plantarflexion plantars planum planus plasmacytoid plasmapheresis platelets plegia pleural pleurisy plica
        pneumonectomy pneumonia pneumoniae pneumonitis pneumothorax polarisation polyangiitis polyarteritis polycystic polycythaemia polyendocrinopathy
        polyglandular polyhydramnios polymyalgia polyomavirus polyp polypectomy polyuria ponto popliteal porphyria portal portosystemic posterior
        posteroanterior posterolateral posteromedial postnatal postoperative postpartum postprandial posttraumatic potassium praevia precentral preeclampsia
        preganglionic pregnancy preoperative preoptic pressurised presyncope pretectal previa procalcitonin proctitis profunda profundus progesterone
        prognosis progressive prolactin promyelocytic pronator prophylaxis propionyl propria proprioception proprioceptive proptosis prostate prostatectomy
        prostatic prostatitis proteinuria prothrombin provisional proximal pruritus pseudobulbar Pseudomonas pseudoobstruction pseudotumour psoas psoriasis
        psychomotor psychosis pterygium pterygoid ptosis pulpal pulvinar purpura purpuric pustule pyelonephritis pylori pyloric pyometra pyramidal pyrexia
        pyruvic pyuria quadrantanopia quadriceps quadriparesis quadriplegia radial radicular radiculopathy radiograph radiotherapy radius randomisation raphe
        rectal rectosigmoid recurrent refractory regio regurgitation relapse remission renal reperfusion resistant resonance reticulocyte reticulonodular
        retina retinal retinopathy retrograde retroperitoneal retrosternal reuptake revascularisation rhabdomyolysis rheumatica rheumatoid rheumatology
        rhinitis rhinorrhoea rhinosinusitis rhizotomy rhonchi ribonucleoprotein rigidity rigor rigors rolandic rosacea rotator rotavirus rubella ruber rubral
        sacral sacrococcygeal sacroiliac Salmonella salpingectomy salpingitis saphenous sarcoidosis sarcoma scabies scapula schistosomiasis schizophrenia
        sciatica scintigraphy scleral scleroderma sclerosing sclerosis sclerotherapy scoliosis scotoma sedation sedative seizure semialdehyde semimembranosus
        semitendinosus sensitisation sensitivity sepsis septal septate septation septicaemia septoplasty serogroup serology serratus Shigella sialadenitis
        sialic sicca sideroblastic sigmoidoscopy silicosis sinusitis skinfold sleepiness sodium soleus somatoform somnolence spastic spasticity sphenoid
        sphincterotomy sphingomyelinase spiculated spino spinocerebellar spirometry splenectomy splenic splenomegaly spondylitis spondylolisthesis spondylosis
        stabilisation staghorn Staphylococcus statin steatosis stenosis stenotic stent sterilisation sternocostal sternotomy sternum stomatitis strabismus
        Streptococcus striatal stridor stroke stroma stromal struma subacromial subaortic subarachnoid subclavian subcutaneous subdural subepithelial
        sublingual subluxation submandibular submucous subnucleus subscapularis substantia substernal subthalamic succinic sulfonylurea sulphatase supinator
        supplementation suppurativa supraclavicular suprapubic supraspinatus supraventricular sylvian sympatho symptomatic synaptosome synchronisation syncope
        synovitis synthetase syphilis syringomyelia systolic tachyarrhythmia tachycardia tachycardic tachypnoea tachypnoeic tamponade tangentiality tarda
        tarsal tectum tegmental tegmentum telangiectasia telencephalic temporal temporomandibular tenderness tendinitis tendinopathy tendon teres testicular
        testosterone tetanus tetraparesis thalamus thalassaemia thenar thermogravimetry thoracentesis thoracic thoracoabdominal thoracoscopic thoracotomy
        thrombectomy thrombin thrombocytopenia thrombocytopenic thrombocytosis thrombolysed thrombolysis thrombolytic thrombophlebitis thromboplastin
        thrombosis thymic thyroid thyroidectomy thyroiditis thyroplasty thyrotoxicosis thyrotropin tibia tibial tibiofibular tinea tinnitus titer tolerant
        tomography tonometry tonsillectomy tonsillitis toxoid toxoplasmosis trabeculectomy trachea tracheal tracheostomy transabdominal transaminase
        transcarbamylase transcatheter transcranial transcutaneous transferase transferrin transhepatic transluminal transoesophageal transthoracic
        transurethral transvaginal transversus tremor treponemal tricuspid trigeminal triglycerides trigonum triiodothyronine trochanter trochanteric troponin
        truncal tubectomy tuberculosis tuberculum tubulin tubulointerstitial tularaemia tumour tumoural tunnel tympanic tympanoplasty typhi typhoid
        tyrosinaemia ulcer ulnar ultrasonography ultrasound umbilical unilateral uniparental upgoing uraemia uraemic ureter ureteric ureteroscopy ureterostomy
        urethra urethral urethritis urolithiasis urology uroporphyrinogen urticaria urticarial uterine utilisation uveitis vaginal vaginitis vaginosis valgus
        valvotomy valvuloplasty varicella varices varicocele varicocelectomy varicose variola varix varus vascular vasculitis vasculopathy vasectomy
        vasodilator vasopressor vastus venosus venous ventilation ventricular ventriculoperitoneal venule verrucous versicolor vertebra vertebral
        vertebrobasilar vertebroplasty vertigo vesical vesicle vesicular vestibular violaceous virion vitamin vitelliform vitelline vitiligo vitrectomy
        vitreous vivax volar volvulus vulval vulvovaginal vulvovaginitis wheeze xerosis xerostomia xiphoid zonula zoster zygomatic
        """.split(whereSeparator: \.isWhitespace).map(String.init)
    }

    static var drugs: [String] {
        """
        abacavir abaloparatide abatacept abciximab abemaciclib Abilify abiraterone Abiways Abixim abrocitinib acalabrutinib acamprosate acarbose Accuglim
        acebutolol Aceclo aceclofenac Aceclomax Aceclopride Aceden Aceforce Acefox aceglutamide Aceker Acekyor Aceliv Acelive Acemed acemetacin Acemiz Acemol
        Acenac acenocoumarol Acepar Aceplee aceponate acepromazine acetarsol acetazolamide acetohydroxamic acetoin acetonide acetylcysteine aciclovir
        acidandnutritional Acilex Aciloc Acimol acipimox Acipro acitretin Acitrom Acivir aclidinium Aclonac Aclopic Aclovin Aclozest Acmeglim Acmerose Acmetel
        Acnerus Acogut Acolate acoramidis acrivastine Activa Actorab Actrapid Acuclav Acuvin acyclovir Adaferin adalimumab adapalene addaven Addnok adefovir
        ademetionine Adglim Adimox adjuvanted Admenta adrenaline Adride aducanumab Aelcef Aelxim Aerocort afatinib Afitra aflibercept agalsidase Agidol
        agomelatine Airwin Ajaduo Akurit alafenamide alanyl alanylglutamine Alaspan albendazole Albiflam albiglutide albuterol alcaftadine Alcephin
        alclometasone Aldactone aldesleukin Aldigesic Aldosmin alectinib alemtuzumab Alencef alendronate alendronic Alerfix Alerfri Alerid alexitol
        alfacalcidol alfentanil alfuzosin alginate Alifix alimemazine alirocumab aliskiren alitretinoin Alkasol allantoin Allegra Allercet allopurinol
        almotriptan alogliptin alosetron alpelisib Alphacept Alporate Alprax alprazolam alprostadil Altaxel alteplase Altime Altonil Altraday alverine Alvicef
        Alviroz alzheimers Alzolam amantadine Amantrel Amanza Amaryl Amazeo ambrisentan Ambrodil Ambrolite ambroxol Ambulax amcinonide amdinocillin Amidox
        amifostine Amifru amikacin Amikon amilofruse amiloride amilozide aminoglutethimide aminolevulinate aminopentamide aminophylline aminopromazine
        aminopropazine aminosalicylic amiodarone amisulpride Amitel Amitone Amitop Amitrip amitriptyline Amitryn amivantamab Amixide Amlodac amlodipine
        Amlokind Amlong Amlopres Amlosafe Amlovas amobarbital Amoline amorolfine amoxapine amoxicillin amoxiclav Amoxil amphetamine amphoteracin amphotericin
        ampicillin Ampilox Ampoxin amprenavir amsacrine amylmetacresol Anafortan anagrelide anakinra androstanalone Angispan Angizem anidulafungin anifrolumab
        Anobliss Anovate ansuvimab antazoline Antiflu antileprotic antirheumatic antithymocyte apalutamide apitegromab apixaban apomorphine apraclonidine
        apremilast aprepitant Apriglim aprocitentan aprotinin Aptimust Aquasol Aquaviron Aquazide arachis Arachitol Arbitel Arflur arformoterol arginate
        argipressin Aricept Arifix aripiprazole Aristocillin Arkamin Arorab Aroxim artemether artenimol articaine Arvast asciminib Ascodex Ascoril asenapine
        asfotase Asomex asparaginase aspart aspirin Asprito Assurans Asthakind Asthalin Astodol Astofen atacicept Atarax atazanavir Atchol atenolol
        atezolizumab Athrovas Ativan Atocor atogepant atoltivimab atomoxetine Atorec Atorfirst Atorfit Atorica Atorlip Atormac Atorpac Atorsave Atorva
        atorvastatin atosiban atovaquone atracurium atrasentan Atromend Atrovent Augmentin Augpen auranofin aurothiomalate Avamys avanafil Avanair avapritinib
        Avclav avelumab avibactam Avicef aviptadil Avomine Avopact Avoxime avutometinib axatilimab Axicef axitinib azacitidine azapropazone azatadine Azbact
        Azeflo azelaic azelastine Azibact Azicip Aziderm Azikem Azilide Azilife Azilin azilsartan Azimax Azipril Azistar Azithral Azithro azithromycin Aziwok
        Azmarda Azoran Aztolet aztreonam Azulix Azunate Babygesic Bacfen Baclof baclofen Bacstol Bactafuz Bacter Bacticef Bactoclav Bactofix Bactogard
        Bactomin Bactrim Bactum baloxavir balsalazide bambuterol Banocide Baralgan baricitinib Barinat Basaglar Basalog basiliximab Basugine bazedoxifene
        becaplermin Beclate beclometasone beclometdiprop beclomethasone Beclomin Becosules bedaquiline Beipos Bekker belantamab belatacept Belfix belimumab
        Belrin belumosudil bemiparin bempedoic Bempesta Benadryl Benalgis benazepril Bencef bendamustine Bendex bendroflumethiazide Benegut beneldopa Benidin
        Benidip Benipack Benitowa Benizep benorilate benperidol benphothiamine benralizumab benserazide Benxop Benzac benzalkonium benzatropine benzbromarone
        benzgalantamine benzhydrocodone benznidazole benzocaine Benzonix benzphetamine benzydamine benzylpenicillin bepotastine Bepride besifloxacin besilate
        Bestoflox Besvil Betacap Betadine Betagel Betagesic betahistine Betaloc betamethasone Betamil Betapro Betasalic Betasone Betavert betaxolol Betazole
        Betazom bethanechol Betheran Betnesol Betnovate bevacizumab bexagliflozin bexarotene bezafibrate bezlotoxumab Bharglob bicalutamide bictegravir
        bifonazole Bigcef Bilacad Bilachek Bilafav Bilagra Bilambic Bilamont Bilanix Bilast bilastine Bilasure Bilazap Bilazest Bilypsa bimatoprost
        bimekizumab binimetinib Biocef Biocetamol Biogermina Biogesic Biomet Biopod Biopride Biosuganril Biotax Biotor Biovac biperiden bisabolol bisacodyl
        Bisoheart Bisonext bisoprolol bisphosphonate bisulfate Bladmir bleomycin blinatumomab Blisto Bludrox Blumox Blupod boceprevir Bolanz Bonista Bonmax
        Boostim Boostrix bortezomib bosentan bosutinib Botroclot Botropase Brakke brensocatib brentuximab brepocitinib bretylium Brevipil brexanolone
        brexpiprazole Bricarex brigatinib Brigrel Brilinta Brimolol brimonidine brincidofovir Brintop brinzolamide Briscef Britzilam brivaracetam Brivasure
        Brivazen Broadicilin Broadiclox Broclear brodalumab Brodclav brolucizumab bromazepam bromfenac bromhexine bromide bromocriptine brompheniramine Broxin
        Brozeet Brufen Brutaflam Budamate Budate Budecort Budesal budesonide Budetrol bumetanide Bunase bupivacaine buprenorph buprenorphine Bupron Burnheal
        burosumab Buscogast Buscopan buserelin Buspin buspirone busulfan butobarbital butoconazole butylbromide butylscopolamine Buvalor cabazitaxel
        cabergoline Cabgolin cabotegravir cabozantinib Cadcef Caditor Cafage Cafidol calamine Calaptin calcifediol calcipotriol calcitriol caldiamide calmette
        Calpol camsilate canagliflozin canakinumab candesartan Candiderma Candiforce Canditral Canesten cangrelor cannabidiol canrenoate Cansoft Cantop
        capecitabine caplacizumab capmatinib capreomycin Capricef Captiva captopril carbachol carbamate carbamazepine carbamide carbenoxolone carbetocin
        carbidopa carbimazole carbinoxamine carbocisteine carbohyd carbomer carboplatin carboprost carboxamide carboxymaltose Cardace Cardirose Cardivas
        Carebet Carecef careldopa carglumic cariprazine carmellose carmustine Carnisure carnitine Carnitor carprofen Carryl carteolol carvedilol caspofungin
        Cataspa catumaxomab Caudicef Cavmox Cebran cefaclor cefadroxil Cefakind cefalexin cefamandole Cefamed Cefaxil cefazolin Cefcon cefdinir Cefdox
        cefepime Cefest Cefever Ceffblu Ceffex Ceficad Ceficheck Ceficod Ceficorn cefiderocol Cefidol Cefigem Cefihexa Cefikos Cefilab Cefimak Cefimax Cefime
        Cefinex Cefinip Cefipal Cefipan Cefiryl Cefitoss Cefivin Cefivir Cefiwel cefixime Cefixwell Cefizoid Cefjas Ceflet Ceflik Ceflox Cefmann Cefmol Cefnus
        Cefocef Cefochek Cefolac Cefonus Cefopen cefoperazone Cefoprox Cefora Ceforf cefotaxime cefotetan Cefovin Cefoway cefoxitin Cefpar cefpirome
        cefpodoxime Cefpopen cefprozil cefradine Cefredrox Cefrock Cefrox Cefscan Cefscot Cefsung ceftaroline Ceftas ceftazidime CefTec Ceftil Ceftin
        ceftiofur Ceftizone ceftobiprole Ceftocid ceftolozane Cefton ceftriaxone Ceftrivin Ceftron Ceftum cefuroxime Cefvil Cefzet Cefzone celecoxib
        celiprolol Cellcept cemdisiran cemiplimab cenobamate Cepime Cepodem ceramide Cerime ceritinib cerivastatin certolizumab certoparin Cesafe Cetanil
        Cetapin Cetcip Cetfast cetirizine cetomacrogol Cetril cetrimide Cetrish cetrorelix cetuximab cetylpyridinium Cetzine Cfixim chenodeoxycholic Chericof
        Cheston chlohexidine chlorhex chlorhexidine chlormethine chloroprocaine chloroquine chlorothiazide chloroxylenol chlorphenamine chlorpheniramine
        chlorpromazine chlorpropamide chlorprothixene chlortalidone chlorthalidone cholamide cholecalciferol cholesterol cholestyramine cholic
        choriogonadotropin Chymoral Cialis ciclesonide ciclosporin Cidmus cidofovir Cifran Cilacar Cilaheart Cilamin Cilapam cilastatin cilazapril cilexetil
        Cilidin cilnidipine Cilnikem Cilnipres Cilory cilostazol Cilvoryl cimetidine cinacalcet cinchocaine cinnarizine Cintodac Ciplactin Ciplar Ciplox
        Cipralex Ciprobid ciprofibrate ciprofloxacin ciprofloxain Cipron Ciproxin Cipzen cisapride cisatracurium cisplatin citalopram Citimac Citiron Citralka
        Cixcef Cizaspa cladribine Claglid Clamox Clarinova clarithromycin Clarityn clascoterone Clavactum Clavam clavulanic Clavunex Cleargel Clearwax
        Cledomox clemastine clesrovimab clevidipine Clexane climbazole Clincin Clindac clindamycin Clingen Clinsol clioquinol clobazam Cloben Clobenate
        Clobeta clobetasol clobetasone Clobkare clocortolone clodronate clofarabine clofazimine Clofresh clomethiazole Clomic clomifene clomipramine Clonafit
        Clonate Clonax clonazepam clonidine Clonotril Clopam clopidogrel Clopilet Clopitab cloral clorazepate Clotas clotiapine clotrimazole clozapine
        Clozaril Clozet co-amoxiclav co-beneldopa co-careldopa co-codamol co-dydramol co-trimoxazole cobamamide cobicistat cobimetinib cocois codamol codaprin
        codeine Codistar Codylex Cofsils Cognipride colchicine colecalciferol colestilan colestipol colestyramine Colimex colistimeth colistimethate colistin
        Colospa Combiflam Combigan Combihale Combilox Comtrix concizumab Concor Coniphage conivaptan Consivas copanlisib Corbis Cordarone Corditel
        corifollitropin Cortel cortisone Coscopin cosibelimab Cosvate Coughex Covate Covatil Coversyl Cozymin Cremagel Cresar Crestor Crevast Crezone
        crisantaspase Crixan crizanlizumab crizotinib Crocin cromoglicate crospovidone crotamiton crovalimab Cubacef Cuflift Cutisoft Cutrax cyanocobalamin
        Cyblex cyclizine Cyclopam cyclopenthiazide cyclopentolate cyclophosphamide cyclosilicate Cylenc cyprindiol cyproheptadine cyprote cyproterone
        cysteamine cytarabine cytisinicline dabigatran dabrafenib dacarbazine daclatasvir daclizumab dacomitinib dactinomycin Daczim Daflon Dailyglim
        Daktacort Dalacin dalbavancin dalfopristin dalteparin Dalwocef Damita danaparoid Danavish danazol danthramer danthrusate dantrolene dantron
        dapagliflozin Dapaglyn Dapamac Dapanorm Daparyl Dapavel dapiprazole dapoxetine Dapoxy dapsone daptomycin daratumumab darbepoetin daridorexant
        darifenacin Darolac darolutamide darunavir dasabuvir dasatinib datopotamab daunorubicin DavaIndia Davapride Dayclazide debrisoquine decanoate Decdan
        decitabine Decmax Decolic Dectocef decylamine defactinib Defcort Defenac deferasirox deferiprone deferoxamine deflazacort degarelix degludec
        dehydrocholesterol delafloxacin delamanid Delcef Delcon delgocitinib Delsone Deltone Delxone demeclocycline Demoxin denosumab depemokimab Deplatt
        Depran Depsonil dequalinium deracoxib dergocrine Derinide Deriphyllin Deriva Dermiford Dermikem Dermovate Derobin deruxtecan desferrioxamine
        desipramine Deskast Deslor desloratadine deslorelin desloughing desmopressin desogestrel desonide Desowen desoximetasone detemir deucravacitinib
        deuruxolitinib deutetrabenazine Deviry dexameth dexamethasone dexamfetamine dexbrompheniramine dexchlorpheniramine dexibuprofen dexketoprofen
        dexlansoprazole dexmethylphenidate Dexona dexpanthenol dexrazoxane dextroamphetamine dextromethorphan dextromoramide dextropropoxyphene diacetate
        Diamicron diamorphine Diamox Dianorm Diapride diazepam diazoxide dibrompropamidine dibucaine dichlorobenzyl dichlorphenamide dicitratobismuthate
        Diclofam diclofenac Diclogem Diclomol Dicloran Diclotal Diclowin dicloxacillin Dicorate dicycloverine dienogest diethanolamide diethylamine
        diethylcarbamazine diethylenetriamine diflorasone Diflucan diflucortolone diflunisal Digene digoxin dihydrate dihydrochloride dihydrocloride
        dihydrocodeine dihydroergotamine dihydrogen dihydrotachysterol diisopropanolamide diisopropanolamine diisopropylamine diketopiperazine Diligan Dilnip
        Dilona diloxanide diltiazem Dilzem dimenhydrinate dimesylate dimethylacetamide dimethylaminopropylamine dimethylhydantoin dimeticone dinitrate
        dinoprostone dinutuximab Diominic diosmin Diovol diphenhydramine diphenox dipipanone dipivefrine dipivoxil dipotassium Diprobate dipropionate
        diptheria disodium disoproxil disopyramide Disperzyme Distaclor distigmine disulfiram ditetracycline dithranol Dizitac Dizone dobutamine docetaxel
        docusate dolasetron Dolentia Doloflex Dolofresh Dologel Dolokind Dolonex Dolopar Dolowin Doltan dolutegravir Domicef Dompan domperidone Domperon
        Domstal Donamem donanemab donepezil dopamine dopexamine doravirine doripenem dornase dorzolamide Dorzox dostarlimab dosulepin doxapram doxazosin
        Doxcef doxepin Doxime Doxinate doxofylline Doxolin doxorubicin Doxovent doxycycline Doxylab doxylamine Doxypod Dranzen Drogyna dronabinol dronedarone
        Dronis droperidol drospirenone Drotikind Drotin drotrecogin droxidopa Droxyl Dubinor dulaglutide Dulcolax duloxetine Dumcef Duoflam Duolin Duoluton
        Duonase Duonem Duphalac Duphaston dupilumab Duralast Duraplus durlobactam durvalumab dutasteride Duvadilan Duvanta duvelisib Duzela dydramol Dydroboon
        Dydrofem Dydrogest dydrogesterone Dydrosure Dydrowell Dyloop Dynaglipt Dynapar Earwel Ebernet Ebility Ecitom econazole Econorm Ecosprin eculizumab
        Edicef edisilate Edoclof edoxaban Edoxim edrophonium efalizumab efavirenz efbemalenograstim efinaconazole eflapegrastim Eflora eflornithine Efnocar
        Efotel Eglucent elafibranor Elaxim elbasvir Eldeflox Eldervit Eldicet Eldofen Eldoper Elebact eletriptan Elfolin eliglustat elinzanetant Eliquis
        Eliwel Elocon Elonac Elores Elosone elosulfase elotuzumab elranatamab eltrombopag Eltroxin eluxadoline elvitegravir Emanzen emapalumab Embeta embonate
        Emcort emedastine Emeecef Emeset emicizumab Emifix Emikind Emlukast empagliflozin Empaone Emprogest Emsolone emtricitabine enalapril enantate
        enasidenib Enbrel Encicarb encorafenib Encorate Endace Enderm Endoformin Endogest Endoglim Endomal Endoreg Endoxan enfortumab enfuvirtide Enhancin
        enmetazobactam enoxaparin enoximone enoxolone enrofloxacin ensartinib ensitrelvir entacapone entecavir Enteroquinol entrectinib Entresto Envamine
        Enzacef enzalutamide Enzictra Enzocort Enzoflam Enzoheal Enzomac epcoritamab Epidosin Epiduo Epilim Epilive epinastine epirubicin Epitril Epixone
        Eplebless Eplehef eplerenone epoetin epolamine epoprostenol Eposis eprosartan Epsolin eptifibatide eptinezumab Eptoin Equirex eravacycline erbumine
        erdafitinib erdosteine erenumab ergotamine eribulin Eritel erlotinib ertapenem ertugliflozin erythromycin Erytop Escirise escitalopram Esgipyrin
        Esiflo esketamine eslicarbazepine esmolol Esofag Esogress Esolembic Esomac Esomefol esomeprazole Esperal Estamox estazolam estetrol Estrabet estradiol
        estramustine estrone estropipate Estroplus etabonate etamsylate etanercept etexilate ethambutol Ethamcip ethanolamine ethinylestradiol ethionamide
        ethosuximide ethylenediamine ethylsuccinate etidronate etidronic Etilaam etilefrine Etizest Etizola etodolac Etogesic etomidate etonogestrel etoposide
        etoricoxib Etorvas Etoshine Etosys Etotan Etozox etravirine etynodiol Eukroma Eumosone Eumovate Eurepa Eurofenac Euthyrox Evalon Evaserve everolimus
        Evicef evinacumab evolocumab Evoxil Exelon exemestane exenatide Exermet Exmite expectorantand Expotus Extacef Extclav Exylin Exzilor Eyemist Ezedoc
        ezetimibe Faceclin Falcigo famciclovir Famocid famotidine fampridine faricimab Farobact Faronem Fastac Fastclav Fastdoz Fastum Fayozen Febrex Febrinil
        Febuget Feburic Febustat Febutaz Febutec febuxostat fedratinib Feeximm felbamate felbinac felodipine Femicef Femilon Femistra Fempro fenbendazole
        fenbufen Fenceta Fenela fenfluramine Fenium Fenkind fenofibrate Fenolip fenoprofen fenoterol fentanyl fenticonazole Fepanil feredetate Ferinject
        Ferium ferrous Fertomid Fertyl ferumoxytol fesoterodine Fevastin Fevorit Fexacef fexinidazole fexofenadine fezolinetant Fibator Fibroease fidaxomicin
        Fidonal filgotinib filgrastim Fillace Filtim Fimial finafloxacin Finalo Finast finasteride Fincef Finecef finerenone fingolimod Finpecia fitusiran
        Fixbase Fixibact Fixican Fixidif Fiximax Fixiriv Fixlen Flagyl Flamace Flatubust Flavedon Flavospas flavoxate flecainide Flemiclav Flexabenz Flexon
        Flexura Flixotide Flodart Flokind Flomist Floricot Flotral Floxin Floxip Floxwin Flozen fluampicil Fluarix flubiprofen flucloxacillin Flucold
        fluconazole Flucort Flucos Fludac fludarabine fludrocortisone fludroxycortide flumactone flumazenil Flumet flumetasone Flumol Flunarin flunarizine
        Fluner Flunil flunisolide flunitrazepam fluocinolone fluocinonide fluocortolone fluorodopa fluoroestradiol fluorometholone fluorouracil fluoxetine
        flupentixol fluphenazine fluprednidene FluQuadri flurazepam flurbiprofen flutamide Flutibact fluticasone Flutiflo Flutivate Flutiways flutrimazole
        fluvastatin Fluvir fluvoxamine folic folinate Folisurge Folitrax follitropin Foloup Folvite Fomtide fondaparinux Foracort Foraxime Forcan Forcef
        Fordcef Forecox Forglyn Forixone Formin Formistar Formoflo Formonide formoterol Fortius Fortwin Forxiga Fosamax fosamprenavir fosaprepitant
        foscarbidopa foscarnet fosfestrol fosfomycin fosinopril Fosirol foslevodopa fosphenytoin Fospod fostamatinib fostemsavir Fourderm Fpstatin framycetin
        Franxit Freeair Freedase fremanezumab Frisium Fritolev frovatriptan fruquintinib Fruselac Fucibet fulvestrant fumar fumarate fumaric Fungicros
        Furamist furazolidone Furoped furosemide fusafungine fusidate fusidic Fusigen Fusiwal futibatinib Gabacure Gabagesic Gabamax Gabaneuron Gabantip
        Gabanyl Gabapax gabapentin Gabapin Gabatop Gabator Gabawin gadodiamide galantamine galcanezumab Galega galsulfase Galvus Gamaryl Gamascab gamolenic
        Ganaton ganaxolone ganciclovir ganirelix garadacimab Gardasil Gardenal garetosmab Garoin gatifloxacin Gatilox Gatiquin Gaviscon gedatolisib gefapixant
        gefitinib Geftinat gefurulimab gelatin Gelusil Gemcal gemcitabine gemeprost gemfibrozil Gemfos Geminor Gemitrol Gemsoline Gemtide gemtuzumab Gemvert
        Geneglim Genericart GeneVac Gentalene gentamicin Genteal Genxvast Gepride Gerbisa Geriflo Geripod Gesicare Gestapro Gestin Gestofit Gestone
        gestonorone gestrinone Giafix Gibtulio Gifaxin Gilformin gilteritinib gimeracil Ginette Ginkocer givosiran Glador glargine Glaritus glasdegib
        glatiramer glecaprevir Glemont glibenclamide Gliclapack gliclazide Glimaday Glimcloud Glimcor Glimda Glimecaid Glimed glimepiride Glimestar Glimex
        Glimfirst Glimgold Glimibrit Glimicer Glimicord Glimicure Glimicut Glimidac Glimiflo Glimighty Glimilife Glimin Gliminyle Glimipack Glimiprex
        Glimiprime Glimisave Glimison Glimitab Glimith Glimitip Glimitoss Glimivance Glimkar Glimoris Glimpeg Glimper Glimpure Glimrex Glimric Glimstin
        Glimter Glimtin Glimulin Glimzab Glimzen Gliptagreat gliquidone Glisen Glitaray Glizid Glocin glofitamab Glofty Glonac Glorimet Gloristat glucamide
        Glucobay Glucodrive Glucolive gluconate Gluconorm Glucophage Glucored Glucozone Glucreta Gluflozin Gluformin glulisine Glumight glutamine
        glutaraldehyde Gluvilda Gluxit glyburide glycerophosphate glyceryl Glychek Glycichek Glycinorm Glycinova Glyciphage Glycodin Glycohale Glycomet
        glycopyrronium GlyDuo Glykind Glynamic Glynase Glyree Glywohn Glyxambi Glyzest golimumab gonadorelin goserelin Gospas Goutnil govitecan Gramocef
        Grandcef Grandem Graniforce granisetron Gravitor Gravol grazoprevir Greatcef Grenil Grewia Grilinctus Grisovin Grufen guaifenesin guanethidine
        guanfacine Gudcef Gudlax Gudril guerin Gulfadryl guselkumab gutamine Gutclear Gutgermina Gutron Gynaset Gynonys Hadensa Haemaccel haemorrhoidal
        Hairjoy Hairmax Hairouse halcinonide haloperidol Halotop Halovate halquinol hamamalis Hansepran Hapytel Harmoni Hatric Havrix Haxone Headon Healtears
        Healzone Helicet Helpace hemisulphate Hemsyl Hepakind Hepamerz heparin heparinoid Hepbest Hepcvel Heptral Herperax Herpikind hesperidin Hetrazan
        Hetrodox hexacetonide hexanoate Hexaxim hexetidine Hexigel Hexilak hexylresorcinol Hhamclav HHCepo Hhderm Hhfexo Hhfudic Hhlevo HHLite HHMite HHzole
        Hicope Hifenac Higado Hilmet hippurate Hipres Hirudal Histabil Histac Histacet Histafree Histaglobulin Histakind histamine Histaover histidine
        Histoglob histrelin homatropine Homide Hopace Humalog Huminsulin Humira humpapvirus Hungree Hyadry Hyalgan Hyalorx hyaluronidase hydantoin hydralazine
        Hydrea hydrobrom hydrobromide hydrochlorothiazide hydrocodone hydrocort hydrocortisone Hydroeyes hydroflumethiazide hydromorphone hydrotalcite
        hydroxocobalamin hydroxycarbamide hydroxychloroquine hydroxycyclophosphamide hydroxyethylpiperazine hydroxyprogesterone hydroxyquinoline hyetellose
        Hylosoft Hylosurge Hymoist Hynidase Hyocimax hyoscine hyoscyamine Hyperneb Hypersol Hyponat hypromellose Iatromox ibalizumab ibandronate ibandronic
        iberdomide Ibithral ibrutinib Ibstatin Ibuclin Ibugesic ibuprofen icatibant ichthammol Icobit icosapent icotrokinra idarubicin idarucizumab idelalisib
        Idometrol idoxuridine Idrofos ifosfamide Ifytrox Ignalis Igurati Iladac Ilevro iloperidone iloprost Imatib imatinib Imicef imidapril imiglucerase
        Iminoral imipenem imipramine Imiquad imiquimod Immulina immunomodulating Immunorel Immutil Imodium Impoyz Impulog Imuran Inapure inavolisib inbakicept
        Inbilt inclisiran indacaterol Indamet indapamide Indclav Inderal indinavir Inditel Indocap indometacin indoramin inebilizumab Infanrix Infemox
        infigratinib Infinair infliximab Inflox Influgen Influvac ingenol Inhalex Inmecin Innomune inotuzumab Insimox Insitrex Inspiral Instaryl Insuform
        Insugen Insulatard insulin Insuman Intacept Intacoxia Intagesic Intaglip Intajac Intalith Intaspas Intavisc Intazin Invanz Invokana Involym Inzofresh
        iodobenzylguanidine iopromide ipilimumab ipratropium Ipravent Iprazest Iramol irbesartan irinotecan Irivisc isatuximab isavuconazole isetionate
        islatravir isocarboxazid Isofer Isofit Isolin isometheptene isoniazid isonicotinate Isonit Isonorm isophane isopropanolamide isopropanolamine Isordil
        isosorbide isosulfan isotretinoin Isotroin ispaghula isradipine Istamet Istavel Itaspor Itracare Itracef Itracip itraconazole Itralase Itranox Itrasys
        Itratuf Itrazole Itromed Itrostred Ivabeat Ivabid Ivabrad ivabradine ivacaftor Ivamac Ivanode Ivepred ivermectin Ivoral ivosidenib ixazomib ixekizumab
        Jackson Jaducef Jaidol Jakavi Jaknat Jakseas Jakura Jankey Janumet Januvia japanese Japtrine Jardiance Jardom Jectocos Jeetac Jefcof Jencef Jenvac
        Jesmeth Jetace Jigest Jilazo Jimlig Jodapa Joecool Joflam Jofree Johncef Johnlee Joincerin Jointace Jointfix Jointflex Jointguard Jointking JointStar
        Jolavi Jolltrim Jolltrin Jonclav Jordan Joseiz Joshila Jotair Jovail Joyace Joyclav Joycom Joycort Joydol Joykem Joymol Joynap Joyneca Joypride
        Joyspas Jubiflam Jubiglim Jubira Jubivilda Jublin Judiora Juflox Juliana Jupicef Jupicid Jupidox Jupiros Justaday Justin Justkof Justmet Justoza
        Jusvap Juvobin Kamagra kanamycin Kancef Kanceftri Kansel Kapicef Katadol Katcon Kaycide Kaynac Kaypen Keflex Keflor Kefmax Kefotax Kefpod Kefprox
        Kelfer Kemlactin Kenacort Kenadion Kentruff Kepodil Keppra Keraglo Keralin Kerashine Kerendia Kerosite Ketafung ketamine Ketanov ketanserin Ketasma
        Ketazol Ketoalfa Ketobrite Ketocip Ketoco ketoconazole Ketodan Ketodel Ketoflam Ketoflox Ketofly Ketoford Ketofresh Ketograce Ketokem Ketomac Ketomar
        Ketomaster Ketonate Ketoneph Ketonext ketoprofen ketorolac Ketoscalp Ketostar Ketosteril ketotifen Ketotram Ketrip Keytruda Kidodent Kidpred Kidtro
        Kilfat Kimitrip Kineto Kinetozyme Kinpride Kipnol Kitmox Klaricid Klclav Klinface Kofarest Kofeez Koflinctus Kojiplus Kolzep Kombiglyze Kondro Kosfix
        Krampoff Kricef Krimson Kryxana Kufdoz Kuffdryl Kufftas Kufnil Kufril Kurazol Kyocef Kyopod Labebet labetalol Laboderm lacidipine Lacofen lacosamide
        Lacoset Lacrigel Lactifiber Lactihep lactitol lactobionate lactulose Laformin Lametec Lamictal Lamifin Lamisil Lamitor lamivudine lamotrigine
        lanadelumab landiolol Lanoxin lanreotide lansoprazole Lantus Lanzol lapatinib Laretol Lariago laronidase laropiprant larotrectinib Lasilactone Laveta
        Laxolite Laycef lazertinib Lazine lebrikizumab lecanemab Lecetez Lecope ledipasvir Leekuf Leemol Leflox leflunomide Lemolate lenacapavir lenalidomide
        leniolisib lenograstim lenvatinib Leoquin lepirudin lercanidipine letermovir Lethyrox Letoval Letroz letrozole leuprorelin levalbuterol levamlodipine
        Levemir Levepsy Levera Levesam levetiracetam Levigress Levipil levobunolol levobupivacaine levocabastine levocarnitine Levocet levocetirizine Levocin
        levodopa Levoflox levofloxacin levofolinate levofolinic levoglucose levoisomethadone levoketoconazole levoleucovorin Levolin Levomac levomefolate
        levomefolic levomenthol levomepromazine levomilnacipran levonordefrin levonorgestrel levorphanol Levosiz Levosung levothyroxine Levozet Levozin
        Levtrox Lexanox Lexapro Lexipod Lezyncet Libotryp Librax lidocaine Lidocam Lifecare linaclotide linagliptin Linapil Linapride Linares lincomycin
        linezolid Linokem linvoseltamab linzagolix Liofen liothyronine Lipaglyn lipegfilgrastim Lipicard Lipicure Lipigo Lipikind Lipirose Lipisafe Lipitas
        Lipitor Liponorm Lipvas liraglutide lisdexamfetamine lisinopril lispro lisuride Lithosun Livafin lixisenatide Lizoforce Lizomac Lnbloc lodoxamide
        Loette lofepramine lofexidine Loftair Loftidase Logidruf Lomela lomitapide Lomofen Lomotil lomustine lonafarnib Lonazep loncastuximab Longifene
        Lonitab Lonopin loperamide lopinavir loprazolam Loprolif loratadine Loratin lorazepam Lorfast lorlatinib lormetazepam lornoxicam Losanorm losartan
        Lotepred loteprednol lovastatin loxapine Loyzide Lubimoist lubiprostone Lubistar Lubrex Lubrijoint Lukast Lukotas Luliact Lulibet Lulican luliconazole
        Lulifin Luliford Lulilok Lulipex Lulizol lumacaftor lumasiran lumefantrine Lumerax lumiracoxib Lupigest Lupisit Lupisulide Lupisulin Lupituss Lupride
        lurasidone luspatercept lusutrombop lutropin Lyceft lymecycline Lyrica Lysoflam Macbery macimorelin macitentan Macpod Macrobid macrogol Macsart
        Mactuss Maczone Madopar mafenide maftivimab magaldrox Magnex Mahacef Mahaflox Mahagaba Mahamet Maintane Malirid maltol mandelic Manforce maprotiline
        maraviroc marbofloxacin marboxil margetuximab maribavir marstacimab Martifur Materna Maxcef Maxformin Maxgalin Maxicef Maxiflo Maxmala Maxtra mazindol
        Mazocef Mcrotel mebendazole mebeverine mebutate mecamylamine mecasermin mechlorethamine meclozine mecobalamin Mecofol mecysteine Medicef Medisalic
        Meditrax Medkuff Medomol Medona medoxomil Medrol medronic medroxyprogesterone mefenamic Mefkind mefloquine Mefmol Meftagesic Meftal Megalis Megamox
        Meganeuron Megapen Megapod megestrol meglumine Melacare Melalite Melamet Melfix Meloset meloxicam melperone melphalan Meltolan Melzap memantine
        menadiol menotrophin mepenzolate mepivacaine mepolizumab Meprate meprednisone Mepresso Mepride meprobamate meptazinol mepyramine mercaptamine
        mercaptopurine Meromac meropenem Merosure Mesacol mesalamine mesilate mesna mesterolone mestranol mesuximide mesylate metabol Metacin Metafort Metagil
        Metapro metaraminol Metaspray metasulphobenzoate Metfaith metformin methamphetamine methazolamide methenamine Methergin methiamol methimazole
        methotrexate methoxamine methoxsalen methoxy methoxyflurane methscopolamine methsuximide Methycobal methylbromide methylcellulose methylcobalamin
        methyldeoxycytidine methyldopa methylnaltrexone methylprednisolone methyltestosterone methysergide metilsulfate metipranolol Metital Metocard
        metoclopramide Metofid Metolar metolazone metoprolol Metosartan Metpil Metpure metreleptin Metride Metrogyl Metrohex metronidazole Metsmall Metwin
        metyrapone Mexate mexiletine mianserin Mibeta micafungin Micogel miconazole Microcef Microdox Microgen Miczone midazolam midodrine midostaurin
        Mifegest Migace migalastat miglustat Migrabeta Migranil milbemycin Milflox milrinone milsaperidone Minglip Minipress Minirin minocycline Minokem
        Minolast Minscalp Mintop Miprogen mirabegron Mirago mirdametinib mirikizumab Mirtaz mirtazapine mirvetuximab misoprostol mitomycin mitotane
        mitoxantrone mivacurium Mixtard mizolastine Mizral Mobizox mobocertinib moclobemide modafinil Modalert Modlip Modula moexipril mofetil mogamulizumab
        Mokcan molgramostim molnupiravir Momate Momeflo momelotinib mometasone Monast Moncid Mondeslor monobasic Monocef monoethanolamide monoisopropanolamide
        mononitrate monosulfate Monotax Montair montana Montas Montaz Montecip Montego Montek montelukast Montemac Montewok Monticope Montus Morbifix Mormect
        morphine Morxone mosunetuzumab Mounjaro Movexx Movicol Moxbro moxetumomab Moxfit Moxica Moxicin Moxicip Moxicon Moxifed moxifloxacin Moxiforce
        Moxigram Moxikind Moxilink Moxilium moxisylyte Moxizest Moxnecs moxonidine Moxovas Moxxil Moxybless Moxycon Moxysung Moxzer Mucaine mucate Mucinac
        Mucolite Mucomix Mucopain Mycoclin mycophenolate mycophenolic Myoril Myospas Myospaz Myotop Mypred Mytrip nabilone nabumetone Nadibact nadolol Nadoxin
        nafarelin nafcillin naftidrofuryl nalbuphine naldemedine nalidixic nalmefene naloxegol Naltima naphazoline naproxen naratriptan narsoplimab Nasivion
        Nasonex Nasyle natalizumab natamycin nateglinide Natrilix Natrise Naturogest Naxdom naxitamab Nazomac Nazoset Nebasulf Nebicard Nebistar nebivolol
        Nebzmart necitumumab nedocromil nedosiran Neepod nefazodone Nefodol nefopam Nefrosave Nefrozon Nefzon nelarabine nelfinavir Nemocid nemolizumab Nemoxy
        neomycin Neopride Neoral Neorelax Neosporin neostigmine nepafenac Nepalact Neptaz neratinib Nervic Nervijen Nervite Nervmax Nervowish Nervup
        netarsudil netilmicin netupitant Neugaba Neukine Neurobion Neurofit Neurokem neuromuscularar Neurotrat Nevanac Nevarid nevirapine Newcita Newtel
        Nexclav Nexito Nexium Nexovas Nexpro Ngsart niacinamide Nicardia nicardipine nicorandil Nicostar nicotinamide nicotinates Nidcort nifedipine Niftas
        Niftran nifurtimox Nikoran nilotinib nilutamide Nimcef nimesulide Nimodip nimodipine Nimprex Nimron Nimsaid Nimucet Nimulid nintedanib Nintena
        Nioclean nipocalimab niraparib nirmatrelvir nirsevimab Nishflam nisoldipine nitazoxanide nitisinone Nitocef Nitofix Nitravet Nitrobact Nitrobest
        Nitrocontin Nitrofur nitrofurantoin Nitrolong Nitrosun nivolumab Nixpod nizatidine Nizonide Nizral Nocold Nodard Nodimox Nodosis nomegestrol Nomxime
        nonivamide nonoxinol Nootropil noradrenaline norethisterone Norflox norfloxacin norgestrel Norlut Normaxin Nortipan nortriptyline Norvent Nostra
        Notemp Novacef Novaclav Novamox Novastat Novazone Novefos Novelon Novogermina Novomix Novorapid Noworm noxytiolin Nucort Nucoxia Nuforce Nuglim Nuhenz
        Nukast Nulify Nulong Nupenta Nurofen Nurogab Nurokind nusinersen Nutrol Nxclav nystatin Obactin obeticholic Obetohep obiltoxaximab Obimet obinutuzumab
        Ocabile Occumox Oceclo ocrelizumab octadecanamide octadecenamide octenidine octreotide Octride Ocupol Ocurest Ocuvir odesivimab Odicef Odimont Odiwac
        Odoxil ofatumumab Oflabin Oflajet Oflaquin Oflatoon Oflobid Oflochem Oflokem Oflokos Oflolin Oflomac Ofloriv Oflotas Oflotoss Oflowin ofloxacin
        Ofpodox Oframax Ofrivid Okacef Okacet Okamet Olaford olamine Olancare Olanex olanzapine olaparib Olapax Olapin Olcure Oleanz Olegard Oleptal Olglimide
        Olimab Olimelt Olizon Olmark Olmedose Olmefast Olmesar olmesartan Olmetime Olmetor Olmetrack Olmetrol Olmezest Olmibid Olminac olodaterol Olopat
        olopatadine Olpress olsalazine Olsavas Olsertain Oltaur olutasidenib Olvance Olymprix Olypon omadacycline omalizumab omaveloxolone ombitasvir
        omeprazole Omflox Omnacortil Omnapil Omnicef Omniclav Onabet ondansetron Ondero Ondistar Onecan Onetrix Onitraz Onixim Ontears Oosure opicapone
        Opiprol Optibex Optimox Optineuron Optive Oracool Oraflora Orasep Oratil Oraways Orcerin Orcibest orciprenaline Ordent orforglipron Orgamox Oricitral
        Oripod Oritaxim Oritel Orixone orlistat Ornida ornidazole Ornigreat Orofer Oroflox Oromol orotate orphenadrine Orsocef Orthodex oseltamivir
        osimertinib Osmozer ospemifene Osteofos oteracil oteseconazole Otiflox Otocin Otogesic Otorex Otrivin Overxon Ovigyn Ovuloc oxacillin Oxalgin
        oxaliplatin oxandrolone oxazepam Oxcarb oxcarbazepine Oxeltra Oxerute oxetacaine Oxetol oxibendazole oxiconazole Oximox Oxipod oxitriptan oxitropium
        oxprenolol Oxramet oxybate oxybuprocaine oxybutynin oxycodone Oxydex oxyhydroxide oxymetazoline oxymetholone oxymorphone oxypertine Oxyspas
        oxytetracycline oxytocin ozanimod Ozempic ozenoxacin Ozewid ozogamicin Ozomet Ozovas Pacimol Pacinova Pacitane paclitaxel pacritinib padimate
        palbociclib palifermin paliperidone palivizumab palonosetron palopegteriparatide Pamagin pamidronate pamidronic Pancef pancuronium Panderm Pangraf
        Panido panitumumab Pankreoflat Panlipase panobinostat Pantafol Pantakind Pantin Pantocid Pantodac Pantonix Pantop pantoprazole Pantosec papaveretum
        papillomavirus paracetamol Paracin Paracip Paramet Parasafe parasiticidal Parawel Paraxin parecoxib paricalcitol paritaprevir Parkin Parkitidin
        paromomycin paroxetine pasireotide Paternia patiromer patisiran Paxidep Paxonil pazopanib Pedicloryl pegaptanib pegaspargase pegfilgrastim pegol
        pegvisomant pembrolizumab pemetrexed pemigatinib penciclovir Penegra penicillamine Penidure penpulimab Pentab pentahydrate Pentanerv Pentids
        pentobarbital pentosan pentostatin pentoxifylline peppermint Pepsigard peramivir perampanel pergolide pericyazine perindopril Perinorm Permite
        Peroclin perphenazine Persol pertuzumab pethidine Petril pexidartinib phenazone phendimetrazine Phenergan phenindione pheniramine phenobarbital
        phenothrin phenotrope phenoxybenzamine phenoxyethanol phenoxymethylpenicillin phenprocoumon Phensedyl phentolamine phenylbutyrate phenylprop
        phenylpropanolamine phenyltoloxamine phenytoin Phexin Phlogam pholcodine physostigmine phytomenadione pibrentasvir Piclin picosulfate Pilorute
        pimecrolimus pimicotinib pimozide pindolol pioglitazone piperacillin piperaquine piperazine pipobroman pipotiazine Piptaz piracetam pirenzepine
        pirfenidone Piriton piroxicam pirtobrutinib pitavastatin pitolisant pivalate pivekimab pivmecillinam pizotifen Placentrex Placida Planep Planokuf
        Plaquenil Plavix plazomicin plecanatide plerixafor Pletoz plozasiran Pneumovax podophyllotoxin podophyllum Polaramine polatuzumab policosanol
        polihexanide poloxamer polyamide Polybion Polyclav polynoxylin polysulfate polythiazide pomalidomide ponatinib Popson porfimer posaconazole povidone
        Povinanz Powerflam Powergesic pozelimab pralatrexate pralsetinib pramipexole Pramirol pranobex prasterone prasugrel pravastatin Prazopress prazosin
        Predmet prednisolone prednisone Pregaba pregabalin Pregabid Pregacip Pregacon Pregastar Pregator Pregeb Pregnidoxin Premarin prenozide prepartions
        Prevenar Prexol prezatide Prichek pridinol prilocaine Primacort primaquine primidone Primol Primolut pristinamycin Prizide procainamide procaine
        procarbazine prochlorperazine Proctosedyl procyclidine Prodep proflavine Prograf proguanil Progynova Prolet Prolia Prolin Prolomet Proluton promazine
        promethazine propafenone propamidine propantheline proparacaine propionamide propiverine propranolol Propygenta propylamine propylthiouracil
        propynylbutylcarbamate Propysalic Prostagard protamine Protera Prothiaden protirelin protriptyline Provanol Provironum proxamol proxymetacaine Prozac
        prucalopride Pruease Pruvict Psorid Pubergen Pulmicort Pulmocef Pulmoclear pulmon Pylokit pyrazinamide Pyridium pyridostigmine Pyrigesic pyrilamine
        pyrimethamine pyrrolidone Qbisan QBlend Qenopram Qizace Qnerve QPride Qslera Qtencare Qtenol Qtripil Qtskin Quacool Quadmox Quadrajel Quadri
        Quadriderm Quadriline Quadrovax Qualiderm Qualket Quamoist Quanep Quapat Quaridram Quatisure quazepam Qucophene Qudict Qudraforce Queengest Queezy
        Quelite Questa Quetalent quetiapine Quetigress Quetimen Qugest Quicktuss Quicnac Quikace Quikcet Quikhale Quiklor quinagolide quinapril quinidine
        Quininga Quinocin Quinoflox Quinpram Quinpride Quintega Quintor quinupristin Quinvaxem Quitderm Quitin quizartinib Qumoxi Quriderm Qusopan Qustain
        Quticool Qutiwel Qutroy Qutzal Qwikderm Rabalkem Rabekind Rabemac rabeprazole Rabesec Rabesym Rabezol Rabicare Rabicip Rabigo Rabimed Rabiprez Rabitis
        Rabium Rabivax Rabizole Rablet racecadotril Raceclo Raciper Raciraft ractopamine Radifix Rafron Rajcef raltegravir raltitrexed Ramcet ramipril
        Ramistar Ramitorva ramucirumab Rancad ranelate ranibizumab Ranidom ranitidine Ranolaz ranolazine Ranozex Ransod Rantac Rantop rapeseedamide Rapiclav
        Rapilif Rapitus rasagiline Rasalect rasburicase ravulizumab raxibacumab razoxane Rcifax Reactin Rebagen reboxetine Recita Reclide Reclimet Recofast
        Recopress Redotil Regaine Reglan regorafenib Reheptin Rejoint Rekool relatlimab relebactam Relicef relugolix remdesivir Remetor remibrutinib Remicade
        remifentanil remimazolam Remylin Renerve Renocrit Renolog Renosave repaglinide repotrectinib reslizumab resmetirom Resner Resodim Respicure Respira
        Resque Resteclin Restonorm Restyl Reswas retapamulin reteplase retifanlimab retigabine Retracef Retrafix Revcef Revelol Revidox reviparin Revlamer
        Revocon Revolade revumenib Rexcof Rexidin Rexipra rezafungin Rhinocort Rhinowell ribavirin ribociclib Ricpar rifabutin Rifagut rifampicin rifamycin
        Rifaxigyl rifaximin rilonacept rilpivirine Rilutor riluzole rilzabrutinib rimantadine Rimceft rimegepant rimexolone rimonabant Rinolife riociguat
        Riomet ripretinib risankizumab Riscon Risdone risedronate risedronic Risnia Risperdal risperidone Rispond Riswel Ritecef ritlecitinib ritodrine
        ritonavir rituximab Rivaban rivaroxaban rivastigmine Rivotril Rixone Rizact rizatriptan Rizole Roaccutane robenacoxib Robitrax Rocephin Rockcef
        rocuronium rofecoxib Roflair roflumilast rolapitant Roliptin Roliten Romilast romiplostim romosozumab ronidazole Ropark ropeginterferon ropinirole
        ropivacaine Rosave Roscillin Roseday rosiglitazone Rosleaf Rosloy Rospitril Rosubest Rosucus Rosufit Rosukaa Rosukem Rosuless Rosulife Rosuline
        Rosulip Rosumac Rosumend Rosupack Rosurica Rosuson Rosuva Rosuvas rosuvastatin Rosuvotin Rosycap rotigotine Rotomox roxadustat Rozagold Rozalet
        Rozanex rozanolixizumab Rozavel Rozfirst Rozucor Rozudoc Rozustat rubefacient rucaparib rufinamide rupatadine Rutoheal rutosides ruxolitinib Ryaltris
        Rybelsus ryeqo Ryzodeg sacituzumab sacrosidase sacubitril safinamide Saftrax Salbair Salbetol salbutamol salicylamide Salisia salmeterol samidorphan
        Sancef sapropterin saquinavir sarecycline sarilumab Sartel satralizumab Satrogyl saxagliptin Saxenda Scabex Scaboma Scitarel scopolamine Scotfix
        sebelipase Sebifin Sebonac Sebowash Seclofen secnidazole Secnil secobarbital Sectocef secukinumab Sefnix Sehcef selegiline Seloken selpercatinib
        selumetinib Selzic semaglutide senna sennosides Sensiclav Sensival Seprix Septrin Seradic Serchcef Serenace Seretide sermorelin Serofin Seroflo
        Seropax Seroquel Seroxat serrapeptase sertaconazole sertindole sertraline Servil Setolac sevabertinib sevelamer Sevista Seytri Shelcal Shinepath
        Shoncef Sibelium sibeprenlimab sibutramine Sificet Signoflam sildenafil Sildoo Silodal silodosin Silofast Silotime siltuximab Silverex simalcite
        simeprevir simeticone simvastatin Sinarest Sinemet sinensis Singulair siponimod sirolimus Sirolon Sitacip sitagliptin Sitaglyn Sitahenz Sitara Sitaxa
        sitaxentan Sitazit sitosterol Sizodon Skelebenz Skinlite Skinshine Skizotus sodiumphos Sofinox sofosbuvir Soframycin Solfix solifenacin Soliten
        Soliwax Solofix Solopose Soltus Solucort somapacitan somatorelin somatrogon Somavent Sompraz Sonaflam sonidegib Sonocef sonrotoclax sorafenib
        Sorbiline Sorbitrate sotagliflozin sotalol sotatercept Sotret Soventus Spanflox sparsentan Spasmo Spasmodart Spasmonil Spectratil Spenzo spesolimab
        Spinfree Spiriva Spiromont spironolactone Sporanox Sporidex Stablanz Stafcure Stalix Stamlo Stanlip stanozolol Starnac Starpress Statiga Statpure
        stavudine StayHappi Stemetil Stenix sterculia stibogluconate Stiloz stiripentol Storvas streptodornase streptomycin Strocit Stugeron Stugil Styptovit
        subgallate Sucrafil sucroferric sufentanil Sufrate Sugamet Suganril Sugest Suhagra sulbactam sulbutiamine sulconazole sulfacetamide
        sulfachlorpyridazine sulfadiazine sulfadimethoxine sulfadoxine sulfamethoxazole sulfamethoxypyridazine sulfapyridine sulfasalazine sulfate sulfates
        sulfathiazole sulfide sulfinpyrazone sulfonate Sulforyl sulfoxide sulfur sulindac Sulisent sulopenem sulphate Sulpidon sulpiride sultiame sumatriptan
        Sumoflam Suncef Sundoxim sunitinib Sunmox sunvozertinib Supacef Supercef Superspas Surfaz Sustanon Susten sutimlimab suxamethonium Switglim Sylate
        Symbal Symbicort Syndopa Syntran Syofix Syscan Sysgesic Sysron Systane Szetalo Tabdoz Tabocef tacalcitol tacrolimus Tacroz Tadacip Tadact Tadaflo
        tadalafil tafamidis tafasitamab tafenoquine tafluprost Tagamox talazoparib taletrectinib Taloprex talquetamab Tambac Tamdura Tamiflu Tamodex
        tamsulosin Tandox Tanfix tapentadol Targit Targocid tarlatamab tartrazine Taurmox taurolidine Taxone Tazact tazarotene Tazlive Tazloc tazobactam
        Tazocin Tazomac Tazpure Tazzle tebipenem teclistamab Teczine tedizolid teduglutide tegafur Tegretol teicoplanin Tekaira Telaid Telapp telaprevir
        Telbid telbivudine Telbrit Telcianil Telcure Teldawn Telday Teleact Telefix Telekast Telfast Telicus Telinor telisotuzumab Telista telithromycin
        Telkonol Tellzy Telmaset Telmecaid Telmed Telmend Telmeron Telmicam Telmichek Telmidoz Telmiget Telmijub Telmikaa Telmikind Telmipil Telmiprime
        Telmiride Telmirose telmisartan Telmisat Telmitan Telmitic Telmito Telmivas Telmizem Telnyle telotristat Telpha Telpres Telprime Telsant Telsar Teltas
        Teltexa Telvas Telwake Telzen Telzox Telzun temazepam temocillin temoporfin temozolomide Temsan temsavir temsirolimus Tendia tenecteplase
        teneligliptin Tenepride tenidone Teniva Tenlimac tenofovir Tenovate tenoxicam Tenvir teoclate teplizumab tepotinib teprotumumab terazosin terbinafine
        Terbinaforce terconazole terfenadine Terfin teriflunomide Terifrac teriparatide terizidone terlipressin Termin terpin tesamorelin testolactone
        Testoviron tetrabenazine tetracaine tetracosactide tetracycline tetradecyl tetrahydrochloride Texacef Texakind Texcef tezacaftor tezepelumab
        thalidomide Theofix Theomox theophylline Theoxime Thermaset thiamine Thioage Thioquest thioridazine thiosulfate thonzylamine Thrombophob Thyronorm
        Thyropax Thyroup Thyrox thyroxine tiabendazole tiagabine tiaprofenic tibolone ticagrelor ticarcillin ticlopidine Tigatel tigecycline tildrakizumab
        tilmanocept tiludronic timolol Timzid Tinfal Tiniba tinidazole Tinnex tinzaparin tioconazole tioguanine tiopronin tiotropium tipiracil tipranavir
        tirbanibulin tirzepatide tislelizumab tisotumab tivozanib tizanidine tobramycin toceranib tocilizumab tocofersolan tocopheryl tofacitinib Tofajak
        Tofashine Tofatas Toficalm Toflox tolcapone tolfenamic tolnaftate Tolperitas tolterodine tolvaptan Tolvat Tonact Topamax Topcef Topcid topiramate
        Topisal topotecan torasemide toremifene Torglip toripalimab Torleva Tormax Tormoxin Torplat torsemide Torsigard Torsinex Torvate tosilate Tossex
        Toujeo tovorafenib trabectedin Trajenta tralokinumab tramadol Tramazac trametinib trandolapril tranexamic Tranostat transmisson tranylcypromine Trapic
        trastuzumab Travatan travoprost Traxol Traxon tremelimumab Trenaxa trenbolone Trental treosulfan Tresiba Tretin tretinoin Tretiva triamcinolone
        triamterzide triazolam Triben tricaine trichlormethiazide triclabendazole triclofos triclosan Tricort trientine triethylamine trifarotene
        trifluoperazine trifluridine Trigabantin Triglynase trihexyphenidyl triisopropanolamine trilaciclib trilostane Triluma trimeprazine trimetaphan
        trimetazidine trimethobenzamide trimethylamine trimipramine Trimox trimoxazole Trinerve Trinicalm trinitrate Trinox Triolmezest tripelennamine
        tripotassium Tripride triptorelin trisilicate Trisys Tritus Trivolib Trixon trolamine trometamol tromethamine tropicamide tropisetron tropolone
        trospium Troxom Trucef Trumox Trusten Tryptomer tucatinib Tufcid Tugain tulathromycin Turbocort Turbovas Tussin Twinblok tylosin tyloxapol Typbar
        Tyrodin Ubicar ublituximab ubrogepant Ucocil Udcament Udgrace Udihep Udiliv Udimarin Udinol Udiwok Udlive Udosis Uficef Ugesic ulipristal Ulitas
        Ulticlav Ultiderm Ultifix Ultitar Ultrabrain Ultrabrite Ultracet Ultracid Ultraheal Ultram Ultramax Ultramed Ultramol Ultranise Ultrasoothe Ultrazac
        Ulyses umeclidinium umirolimus undecanoate undecenoates Unibrom Unicalcin Unicarbazan Unicif Unicontin Uniderm Unidol Uniprogestin Unistar Unizuva
        Unogesic Unpreg upadacitinib Urdiogem Urdohep Urgendol Uribid Urifast Urifree Urifur Urikind Uriliser Urilosin Urimax Urinif Urinorm Uripil Uripro
        Uriron Urisol Urispas Uritin Uritop Urivel Urivoid Urivron Uriwell Urizee Urofit urofollitropin Urografin Urosol Urotone Ursetor Ursobiac Ursocad
        Ursocol ursodeoxycholic Ursodil Ursodox Ursokem Ursolic Ursolid Ursomax Usibon ustekinumab Utergin Uticept Utichek Utodin Uzimet vaborbactam
        vadadustat valacyclovir valandestradiol valbenazine Valbet Valcivir valdecoxib Valera valerate Valest Valgan valganciclovir Valium Valparin valproate
        valproic Valprol valrubicin Valsac valsartan Valtrex Valzaar vamorolone vancomycin vandetanib Vanlid Vantaxa vardenafil varenicline Varimax Vasafe
        Vasfree Vasocon Vasoglor Vasograin vasopressin VaxiFlu Vaycef vecuronium Vedapride vedolizumab Veldrop velpatasvir Veltam vemurafenib venetoclax
        venlafaxine Venlor Venpres Ventab Ventidox Ventimox Ventirex Ventolin Ventryl Venusmin verapamil Verbet vericiguat Verifica Vermisol Vermor Vernace
        Verocet Verquvo Versidep verteporfin Vertidom Vertiford Vertistar Vertizac VesiBeta Vetory Vexifix Viagra vibegron Victoza Vidacef vigabatrin Vigamox
        Viganext Vigora Vigore vilanterol Vildagard vildagliptin Vildamac Vildapride Vilnip vilobelimab viloxazine Vilpower vimseltinib vinblastine Vincef
        vindesine Vinglyn Vinicor vinorelbine Vintel Viraday viron Viropil Visanne Visbiome Viscodyne Viscojoy vismodegib Vistaglim Vitaneo Vitaresp Vitcofol
        Vivian Vivocef Vivocet Vogipax voglibose Voglimac Voglinorm Voglistar Voglitor Voglow Vogloyd Volapride Volibo Volicure Voligesic Volini Voltaren
        Voltarol Vomiford Vomikind Vomilast Vominil Vominos Vomistop Voncef vorasidenib voriconazole Vorier Vortidif vortioxetine Voveran Voxicef Voxigain
        voxilaprevir Voxitin Vozuca Vriace Vrimox vutrisiran Vymada Vyosef Wakcef Wakcerin Wakfree Waklert Walacort Walamox Walamycin Walapan Walaphage
        Walavin Walazit Walcobal Walformin Walhistine Walimont Walkfree Wallrex Walpar Waltuz Wanixim Wantac Warclav warfarin Warnac Wartsrub Waxactin Waxnil
        Waxoff Waxolve Waxonil Waxrid Waxrim Waxsoft Waxyclean Waylac Wegalin Wegamycin Wegovy Welcef Weldinide Weldryl Welfit Welhart Wellamo Wellcal
        Wellnerve Welminic Welpar Welset Weltelmi Welten Weltoss Weltron Welvida Weteye Wetica Wettox Wikoryl Wilcef Wilcoxia Willgo Winaid Wincold Wincorex
        Windlas Windose Winfex Winfix Wingesic Winitro Winkast Winodryl Winolap Winspasmo Wintin Woederm Wokadine Wokderm Wokride WokRise Wolslim Womenox
        Wonride Wormex Wormin Wosulin Wowrab Wozyme Writex Wyflox Wyncoril Wysolone Wytrol Xadomet Xafinact Xalacom Xalatan Xaldinac Xaliderm Xanfix Xanilax
        Xapilis Xarelto Xavian Xbaren Xecute Xelium Xeljanz Xeloda Xemasin Xenaclin Xenadom Xenobid Xepinoxin Xerofast Xeroflam Xerofung Xeromol Xerotil
        Xgrast Xicaine Xictra Xidorin Xigduo Ximeceff Ximoren Xintof Xiotil xipamide Xircox Xirtam Xoclave Xolabin Xolair Xonift Xoritas Xovatra Xsulin Xtandi
        XTPara Xtralite Xultophy Xyclav Xygrel xylazine Xylocaine Xylomet xylometazoline Xylomox Xylopan Xylutide Xymoheal Xynova Xytram Yakrit Yalithim
        Yamclox Yamiclav Yamini Yashcold Yasmin Yaxoflex Yearcet Yelcef Yemetil Yenocort Yepred Yesbat Yescam Yescef Yescort Yesfexo Yesflu Yesnec Yesoppi
        Yespram Yestic Yestop Yetofol Yetomox Yevozen Yitolinz Ylocold Ymetlo Yodilite Yogabos Yogamet Yogamin Yogaprol Yogaros Yogatel Yogazam yohimbine
        Yomfate Yorcet Yoriclav Yourab Yourclox Yourglu Yourxim Yoxyzine Yozith Ypodox Yugmoxy Yugprol Yukacin Yulose Yutopar Yuvagra Yuvicef Yuviclav Yuvicyp
        Yuvidox Yuviflox Yuvigra Yuvimont Yuvpar Zadonase zafirlukast zalcitabine zaleplon zanamivir zanidatamab Zanocin Zantac zanubrutinib Zaptra Zathrin
        Zatrofix Zavamet zavegepant Zavicefta Zeagra Zeblong Zedocef Zedott Zeebee Zefocef Zeftil Zempred Zenegra Zenflox Zenkind zenocutuzumab Zenoxa
        Zensartan Zentel Zerodol Zerograin Zestocef Zetaglim Zevacef Zevert ziconotide zidebactam zidesamtinib zidocapt zidovudine Zifcas Zifcef ziftomenib
        Ziglim zilganersen Zimigut Zimnic Zimspor Zinase Zincoderm Zincold Zinepra Zinnat Zipant ziprasidone Zisper Zithro Zithromax Zithromin Zitotec Zitran
        Zivast Zixflam Zoderm Zoepan Zofixi Zoladex zolbetuximab Zolcalm Zoldonat zoledronic Zolfresh Zolmist zolmitriptan Zoloft Zolsoma Zomelis Zonalta
        Zonamax Zonbact zongertinib zonisamide zopiclone Zorbax Zosert Zostum zotepine Zotide Zovirax Zoxotrox Zucator zuclopenthixol Zukamin Zukanorm
        Zuprinor zuranolone Zuviston Zyclin Zycolchin Zylocef Zylopred Zymoflam Zyncet Zynwin Zyprexa ZyrCold Zyrova Zyrtec Zytanix Zyvana
        """.split(whereSeparator: \.isWhitespace).map(String.init)
    }

    /// Real words so close to a listed one that they would be changed into it.
    static var lookAlikes: [String] {
        """
        aactive abactum abasaglar abepride abetalipoproteinemia abimet abimeth abipress abizole ablatio abrodyl acancef acarboz acatalasemia acceclomax
        accmethyl accolate acebran aceclomac acecomax acedan aceflu acekar acelic acelyn acemeddy acenaac acenate acenic acenocoumarin acenol acepal acepara
        acepril acepro aceran acetohydroxy aceton acetonuria acetopromazine acetro acetylcellulose acetylcystein acetylpromazine acevir acewok acezip achetiva
        achidol aciboon acibro acichem acidez acilen acimar acimax acinase acipact acipant acirex acizap aclonec aclopam acneris acnovate acondro aconitic
        aconpride acrofacial acromegaloid acrosin acrovin acsolve actal actinomycin acutiva acutrax acvin acyclo acyclomax acycloveer acylin acynac
        adenomatosis adenomectomy adiadochokinesis adimont admox adoxim adrenalone adysplasia aelonac aeruginosin aethimizole afclav afitrox agesik agzicef
        aisunate ajilex akglim aklonac akrosin aksicef aksitram alaryngeal albigesic albutamol alcef alceff alcer aldonil aldosin alefacept aleflox aleukaemic
        aleukemic alfix alkacel allerfex allfix allobarbital allophanamide allorid allsef alltrex alnil alorab alotop alphanine alprazolan alrubicin alsef
        alser altacaine alticlav altoclav altome altpyretic altracid altramox altrex alurid alveoloplasty alvocef amacrine amalar ambrodal ambrosol amclox
        amdox amecef ametop amflox amibiotic amican amicef amiclav amicom amicon amidone amidotransferase amidronate amifree amikcin amiken amikin amiksil
        amiksin amiline aminolevulinic aminophyllin aminopropane aminopyrine aminosalicylate amipred amital amiton amitral amitrilix amitryp amitryplin amixin
        amline amlodpin amlojack amloviz amodimethicone amodox amolin amopenem amopress amoril amoxcil amoxipen amoxul amoxyclav amoxykon amoxylav amoxylla
        amoxypen amoxyplus amphetaminil amphotropic ampilix ampiox ampullar amropenem amtel amtop amycan amyclav amyxin anacrotic anaerococcus analgetic
        anastatica anatrix anazolene androstanolone androstenolone anesthetic anesthetised anesthetized aneurysma anflox angioblastic angioendothelioma
        angiografin angiomatoid angiozem anidox anitryp anocithesia anoscopic anoworm antifertility antiformin antifung antihistidine antihistone antineuron
        antithymosin antril anucort anzimox aortography apexification apodox apophysial aptamox apxaban aramol arbuscula aregenerative aripod arirab arisol
        arispas arize arofix aroflox arotone arterialization arteriopathy arthrographic arthropathia articulata artigesic aryltransferase ascefix ascorbyl
        asenak asepar asiatica asilid asimol asinac asnac asochem asocin asonac asorin asparaginate aspartase asparto aspartokinase aspergillin aspro asroxim
        asthro astorvas atacurium atelencephalic atevan atocin atodin atolva atorvee atril atrophia atrophie atrovas atrovast atroven aulcer aumoxclav
        aureocort auroflox avcef averine avermectin aviflox avixime avocef avoxim avucef axacef axcil axegliptin axformin axiclav axipod axocef axocilin
        axycef axyclav axytram azeclo azeelyn azeemed azelac azelick azeloc azenac azenate azestar azetidine azeton azetro azichem azicom azidro aziflex
        azifran azikam aziken azikyor azilac azilak azilan azilen aziline aziliv azilok aziluk azimed azimel azimor azinac azinate azinol azipar aziprl azipro
        azirise azirock azitas azitez azithas azithes azithree azitma azitoss azitrim azitro azitroy azitru azitus azivar azivil azizap azlin azocin azolide
        azonate azopar azovas aztatin azthreonam azthro aztrone azylin azylon azymed azynor azyrise azythr azythro backtom bactacef bactin bactocef bactor
        balanine balanites barinate baxtel bdroxil bectacef bectiflox bedoxim befixime bencefi benepack benmax benocef benzhydramine benzilate benzimidazol
        benzimidazole benzindamine benzolamide benzomac benzoxazine benztropine benzylate benzylguanidine benzylpenicillinase benzylpenicilloyl berycef
        besylate betabloc betablock betasole betatine betavet betazine bethanecol betran betsalic betsone bevacizab bilacip bilanx bilashine bilaterian
        binflox biocefu biomed biometh biosev biothrax biotol biotrax biozif biphosphonate bipyridine bisulfite blador bleflox blepod blufen bocef bocker
        bondronat brachy brecet bricet bristerone brocet brokxon brolin bromocryptin bromoshine broncheal bronchioalveolar bronchioloalveolar broncholytic
        bronchovin broncolite bronkolyte brotizolam broxine broxino brucef busarlin butabarbital butadione butesone butoxamine byloza caboprost calculosis
        calprofen camcef campicillin camsylate canace canadian canazole candidac candiface canditor canditra cannabidiolic canpride cansol cantoflox canzol
        capcef capromycin capsella capsylate carbamazine carbeneoxolone carbimide carbocysteine carboxamido carbutamide carcef cardiotoxic cardivax careprost
        carmazole carnea carnisurge carrol carticaine cataflam cataracta catcef categorization cauterization cavalla cavizide cavumox cecef cedoc cedryl
        ceeflox cefadrox cefaks cefamax cefamid cefaprex cefatil cefatos cefatriaxone cefawell cefax cefaxime cefbil cefdimax cefdix cefdon cefdron cefdum
        cefekcim cefepim cefeprime cefera ceferox cefex cefexo cefezone cefflo cefichem cefidel cefigen cefihex cefikem cefilac cefilet cefim cefimag cefimaxi
        cefimo cefimox cefine cefinwel cefipel cefirox cefisid cefitek cefitril cefitron cefiwal cefiximon cefixrel cefixum cefizime cefjone ceflab ceflo
        cefmac cefmak cefman cefmax cefme cefodox cefomed cefomol cefones cefonex cefoperazon cefotaxim cefotil cefotum cefowell cefoxil cefoxim cefozone
        cefpodem cefra ceframed cefrax cefreek cefril cefrocef cefroxy cefruxim cefset cefsine cefson cefsyt ceftail ceftal ceftam ceftamycin ceftaz
        ceftazidine ceftech ceftek ceftes ceftever ceftiaz ceftimax ceftirax ceftis ceftisun ceftiz ceftohexa ceftol ceftotan ceftox ceftrax ceftus cefugem
        cefulet cefumak cefumax cefumed cefunex cefura cefurox cefutil cefuxime cefvel cefvista cefwell cefzidime cefzit cefzon celestone celixime cellugyrin
        celopred celostatin cemed cenaze cenmox cenocef centella centran centrolateral centyl ceoflox cephalosporium cephazone cephmak cephonip cephotaxim
        cephradine ceplox ceponate ceptrix ceratitis cerebelum cerebromacular cereflo cerofin cervically cesef cetacaine cetirzin cetral cetrila cetrimin
        cetriz cetrizine cetshine cetycine cetylpyridium cetzone cetzoop cfpod chelidonium chenodeoxycholate cherryl cheval chilclav chillpol chinese chipodox
        chloramiphene chlorazepate chlorectil chlorimipramine chlorix chlormethiazole chlornitromycin chloroacetate chlorocholine chloroethane chloromethane
        chloropropane chloroquin chlorphenamidine chlorphthalidolone cholate choleic cholestanoic chophos choriogonadotrophic choriogonadotropic chromomycin
        chrysin chymase chymotrip cicardia cifex cifiwell ciflan ciflox cifomax cifroxime cifzone cilnidin cilnipine cilock cilodex ciloprost cimnic cinar
        cinarizine cinas cinaz cingular cinmet cinnar cinoxacin cintac cipcin ciplon ciploxine cipril ciprin cipromax ciproquin ciprosis ciprosyn ciprotech
        ciprotek ciproxain cipsem cipzon cistanche cisteen cistum citalo citara citimak cititron citrimin cizcan clamoxy claridin claritin claritus clavamo
        clavatum clavnox clavom clavonex clavonox clearlax clicef clidinium cliface clinidine clinisol clinycin clistin clobacare clobazaa clobet clobetamil
        clocit clomach clomik clomocycline clomox clonex clonis clonix cloniz clonoz clopan clopen clopic cloril clorite closit clothiapine clotiazepam
        cloticasone clotrex clotrin clotus clotuss clovin coamoxiclav cocef codimol codine cofnil cofnyl cofrest colchiceine colica colicine colik colinex
        colxone colzep combimox comtrex concef conchol conicort conivas conpride copod coproporphyrinogen corasol corazol cordia corectomy cornual coronally
        coronaria cortasyl cortexone corticomedial corticool cortil cortisal cortizone coryl cosamin cotrip coufdryl coveril coxinate cozapine cratisone
        cremaffin cricef cricoarytenoideus crobeta crocef cromoglycate crucef cruciata cruzone crycef crykoff cryptorchism cuclav cufdoz cufril culdoscopic
        cumox curatoderm curispas cvate cyclobarbital cycloceff cyclofen cyclomax cyclon cyclophosphane cyclothiazide cyfaxil cyflox cylate cymax cymet
        cyonase cyprin cypromax cypson cyrate cystamine cysteinamine cystineamine cystometric cytax cythro cytolog cytomegaloviral cytometer cytometric
        cytopathology cytoron cytotec danizol danthron danzol dapoxim debrisoquin decamax decidual deconate deepoxy defanac deficort deflakan defnac defocort
        degeneratio dehalogenase dehydrogesterone deklomol delcolic delonix delpoflex delton demcef denzocort deoxyribosyltransferase deoxyuridine
        depolarization desensitization desferriferrioxamine deslar desoxymethasone destal destomycin desynchronization dexalab dexapin dexim dexolan dexomet
        dexon dexonac dextrom diammine diare diavol dicarbonate dicarboximide dichlofenal dichlofenamide dichlorobenzene dichlorobenzoic dichlorophenyl
        dichloroxacillin dicine diclazid dicloflam dicloflex diclogen diclokem diclorain dicloryn dicloxaciclin dicloxacycline dicolik dicomol dicrofenac
        dictamol dicycloverin dicysteine didecyl diepoxide diethylamino diethylnitrosamine diexomet difenac dihematoporphyrin dihydrallazine dihydride
        dihydrocholesterol dihydrocodeinone dihydroergotoxine dihydromorphine dihydrotachysterin diimethiconol diisethionate diisopyramide dilna dilutional
        dimethicone dimethiconol dimethylaminopropionate dimethylaminopropyl dimethylene dimethyllauramide dimethylsulfate dimik dinex dinitrogenase
        diodoxyquinoline diolin diovaal diphasic diphenylhydantoin diphenylhydramin diphenylhydramine dipivefrin diprenorphine dipride diprobath dirox
        disilicate disorganization disphosphate disulphonate diwok docetaxol docsef dolopir doltam dolwin domipan dompon donazol donclav dormicum doxef
        doxidex doxif doxilin doxiprime doxoent doxopod doxorubin doxylin doxynate drofos dromis dropenem droten droton droxal droxtil droxyla droxytop
        dufaximin dulixtyn duloxmine duroxyl duxim duzin dycipar dynamox dysesthesia dyspar dyssynergy eclosion econacort ecwin eczmate edelcef edentata
        edglim edisylate edizone edoxil eerise efexim effimax efixime efloxin efotax efpodox ekacet elagolix eldervita electrokymography elnac elthrocin
        eltram elvanse emcef emetil emezith emfix emflox emidox emiset emmental emsyl enalaprilat enalaprilic enamine enanthate enclomiphene endocrinologic
        endoglin endometryl endoneurium endothelin endoxana endrofloxicin enoflam enoxarin enoxyprin enterochromaffinlike entodermal enzonac epiclin
        epicondylus epilepsia epineuron epiphysial epodox epotin eracoxib erafenac eraflox eramol ergotaminine erifix erozol erymax erypro erythrodermic
        erythroleukemia erythrorhizon erythrosine escigress escimax escistar esilex esiloc esipro esitam esofit esomak esomet esomifyl esomok esophageally
        esophagus esorid esorise espram estanox estogen estom estradiol etanidazole etesevimab etformin ethamsylate ethanedial ethaverine ethenediamine
        ethiflox ethimizole ethinamate ethinylestrenol ethioniamide ethodin ethosuccimid ethosulfate ethoxyethanol ethoxylate ethoxylated ethylbutyrate
        ethylcellulose ethyleneimine ethylenimine ethymisole ethynodiol ethynyltestosterone etino etizox etocoxib etodolic etoflam etoford etofylline etolam
        etonext etorex etorica etorixib etostar etrazole etretin euchroma eudomonas euroflox eventration evermentin evorcoxib evozen exena exicef exiclav
        exigliptin exiler exime exomi exotus extcef extrathyroidal ezimet ezisartan falsitis farxiga fasciclin fasciectomy fayocin febulic febutac febutos
        febutus fecal femiclav feminization femitra femorally fencet fenim fenitoin fenmetrazin fenoximone ferexone fernace feropenem feroxime ferrioxamine
        ferrum ferumoxsil fetiz fexan fexibact fexicef fexim fexin fexina fexlen fexofix fexomax fexun fiber fibrillarin fibroatheroma fibroidectomy
        fibroodontoma fibulare filace fimal fimbriae fimbrial finacet fintel fissura fivocef fivocet fixaction fixational fixin fixinex fixinox fixobact
        flacort flamacet flamese flamrase flanil flavocute flexipod flexira flexiwin flokcin flomet flosun floxcin floxep floxibact floxing flucoz flucozee
        flucus fludoc flufenazin flumazepil flumed flumethasone flumist flumit flunet fluoritop fluoroethylene fluoruracil flupenthixol flusen fluticone
        fluxazole fluxip folica fonazine fordoxime foricef formamide fosenopril fosfotas freenerve fronem fucosyltransferase fudic funar funduscope
        funiculitis furazolidine fursemide fusafungin fusiate fusitis fuximax fynal gabapen gabatol gabawan gabcure gabimax galanthamine galaptin gallamine
        galprofen gammaglobulinaemia gammaglobulinemia gancyclovir gaspaz gastroc gatiwin geetryp gefpod gempride gencef genealogic gentabiotic gentamycin
        gesic gestim gimete ginflox glandulosa glcin glclav glemin glenazee glenmont glicazide glifoprime glifovance gliman glimax glimecure glimetes glimetop
        glimibert glimibrod glimicell glimics glimikare glimilen gliminn glimistin glimiwave glimix glimizone glimmat glimprim glimrox glimser glimtab
        glimtino glimton glimtos glized glocan glocid gloclazide gloformin glomycin glosartan glucomate glucosuria glucozen glucuronide glumet glunase
        glutaminase glutaminate glutaminic glutaminyl glutamune glutardialdehyde glycan glyceraldehyde glycerolphosphate glycerophosphatase glycisave
        glycoheal glyconorm glycosidase glycosine glycosome glycosyl glycosylase glycosylated glydo glyformin glymin glymit glymon glymont glymox glyneed
        glynex glyson glyxone goflam gonadotropic gonorrheal granulosus gspaz guthimine guthymine gutimine habenula haemagglutinating haemagglutinin
        haematomal haemochromatotic haemodiafiltration haemolytica haemolyticus haemophilius haemopoietic halobetasol halopidol halox hamamelose healtroxin
        helcet hemagglutinating hemagglutinin hematomal hematopoetic hematopoietic hematopoietin hematoporphyrin hemiataxia hemobilia hemochromatosis
        hemochromatotic hemodiafiltration hemodialyser hemodialyzer hemoglobulin hemophiliac hemopoietic hemorrhoidal hemorrodil hemostasis hemothorax
        hesperadin hesperetin hestadine heszole hexadecanamide hexamethonium hexamidine hexanicotinate hexobarbital hexzone hidrosadenitis hilyte hipodox
        hirsuties histadin histaminase histamune histidinal histidinase histidinate histidinol histiocytoid histopathologic histover hitrazole hixone
        homatropaire hoxamox humoral hyalinosis hycimox hydroa hydrocil hydromorphon hydrophilus hydroport hydroxycarbonate hydroxychlorochin hydroxycobalamin
        hydroxycortisone hydroxydione hydroxyleucine hydroxylysine hydroxylysyl hymetellose hyoglossal hyperbetalipoproteinemia hypercholesteremia
        hypercorticism hyperesthesia hyperglycinaemia hyperglycinemia hyperintensity hypermetria hypermobile hyperprolinaemia hyperprolinemia hyperreactivity
        hypertensinogen hypertriglyceridemic hypesthesia hypodontia hypoglossus hypophosphatasia hyposensitization hypotony hyzine idiazepam idiopathetic
        iiosure ikacin ilofast imidazolin imidazolium imifix imikon immuneglobulin immunomodulation immunophilin immunoprecipitate imofetil imoist imozide
        impramine incagesic incontinentia indither indoleamine inflagin infraspinous inoflox inovate inovelon inpodox insicort insiflam insulinaemic
        insulinemic interaural interchromatin intermittens interpositum intertragic intertrial intracavernous intracef intracerebellar intracorneal
        intracoronal intraduct intrafascial intravasal intravital intrazole iodipamide iodization iodoacetate iodothyronine iodoxamid iofetamine ioglycamide
        iosat ipriflavone iremia isethionate isofeel isofosfamide isolan isomet isomex isophosphamide isorid isotret isotroy itocin itracure itracyp itrakzol
        itramed itranix itranol itrapride itrasap itrasol itrasole itriben itrocure itronox ivermectol jacral jaiclav jakafi jazmet jeclofen jefex jemcef
        jenclav jeycort jflox jiogest jithro joace joeclav joecort johnclav jonyspas joviclav jovil jymol jytro kafixim kainic kaipan kamitrin kanomycin
        kapocef kapurimycin karnitine kartel kavmox kavopact kayslide kayval kazspas kazvate kefage kefixim keflox keftaaz keftaz kemiceline kenace kencort
        kepri kepry keratocyst keratodermia keratolysis kestrone ketamin ketcon ketimine ketocid ketoglutaric ketohext ketomax ketonac ketoreductase ketozip
        ketozox ketskin ketsol ketzol kifixim kinac kinamycin kinaze kincef kinesthetic kinetik kingpride kinocin kinoflex kiocef kipod kitrazole kleputab
        klocet klojet klomic klonopin klopam kloryl kobazam kocef koditel kofmax kofnil kofrest kokkos koligesic kolik komboglyze koolistin korazol kosace
        koscef kraceclo kramox kritmox krocef kronac krozone ktrax kvmox kylazine kynurenate kyodent labeta labetolol labyrinthus lacef lactoclaav laflox
        lamidox lamizol lamol lanatus lanex lanopin lantas lantibiotic lanzapin lapride lasoride lavifloxacin laxim leavocet lebocin lecetz lecin lecof
        leeflox leegra leekast leekof leevocin leezine leiomyosarcoma lekast lenciclav lenciprazole lenerve lentiviral leosetron lesetron lesuride letflox
        letras leucocytic leucomycin leukast leukemic leukocyte leukostasis levacet levacetylleucine levcef levcet levero levetor levetrix levitor levobupivac
        levocen levocetrizen levocetzine levocit levocon levofcin levoflos levofox levoglin levoglucosan levojet levokon levomax levomeprazin levomethadone
        levomic levonac levonak levopil levopromazine levoquin levora levorin levosan levosert levoset levosin levoson levosys levotrax levotrix levoxil
        levoxin levoxyl levoxyn levozen levozine levozix levoziz levsin levzin lexillin lezin lezine lezyne lflox lifix liflox lincosamide linitis linpride
        lipcee lipisit lipivas lipoblastoma lipocaine lipodox liposarcoma lipoxygenase liprax livocet livocin livosin lobaz lobazam locast locuff loculated
        loculation lofen loflox lokon lomin lonapil lopace lopramide loress losaride losatan losave losfirst lulibert lulibest lulicon lulifen lulisol lulivin
        lulizole lumbarsacral luoxetin lupase lupicet lupicit luprex lusutrombopag luteinizing luxation luzine lyceryl lycine lyflox lymphangioendothelioma
        lymphomatosis lypitaz lysosomally lysurid lyzole lzine macber maclar macrolite macser macsutra madia maginex magnix makpod malacure malariae mallear
        mammectomy manoprolol mantedanib manza maphenid mastocytoma maxalt maxef maxer maxflo maxif maxof mcort mecan mecef meceff meclizine meclocycline
        meconeuron medcef medcuff medea medifoxamine medimol medineuron medio meditraz meditrex medoxi medscef medseff medtrax medullaris meetgyl mefegesic
        mefenaminic mefigest mefixime mefson megace megacholin megamax megamycin mekcef meksamine melastatin melioidosis melmet melozine meltus meningism
        meningitec meningitidis mensacef menthoxy mentopp mentum mepirizole meprazole mepred mericobal merohex meromax merphalan meslacare mesoectodermal
        mesolimbic mesothelin metacarpale metaclopramide metafor metamfetamine metamizol metamizole metamol metatarsale metazine metgyl methacin methamizole
        methanolamine methergine methisazone methobromide methopyrapone methoxyl methylamphetamine methylchlorethamine methyldopate methylhydantoin
        methylpyridinium methylsulfate methylsulfonate methylsulfone methylsulphate methyltransferase methyneuron methypranol methypro metisazone metogard
        metomidate metopil metormin metoshine metosyn metox metoxim metozox metpol metrogel metwon mexaflo mexamine mexcef mexclav mexiletene mezocef mflox
        micef mickcef micolette micolin micromox microsporum microvesicle micsef midaspray mifix migranal migrazine mikacin mikon miloxicam minicycline
        miniprin minoken mintec mintocip miratas mirataz mirtaj mitozantrone mitryp mixsef mizocef mkcef moclobamide mofetyl momtas monacef monascus moncef
        monoblastic monocortil monoethanolamine monoglucoside monophasic monostotic monosulfide monotrate monozide montac monteglo montekast montelux montenak
        montesler montina montocef montop montukast morepenem morexone moxaar moxcil moxcon moxer moxicap moxiclinic moxiclub moxicom moxiconch moxifide
        moxiken moxinate moxinix moxiplus moxiqua moxizen moxlink moxnix moxyclav moxylar moxylik moxymox moxynix moxyplus moxyviz moxyzen moxyzust moxzar
        mpride mucociliary mucogel mucomyks multiclav multipotential multisystem multisystemic multizox mutacin muzolimine mycalolide mycomax mycon
        mycoplasmal mycotoxicosis mydox mydriacyl myelinating myeloblastic mygrain mykacin myocarditic myoglobinuria myographic myosatellite myoside
        myostigmin myrtus myspas mytel naeva nalgesic nalidixin nasformin nasocet nasones natocef natrol naxef nazocept nazole ncold nebramycin neisserial
        neksium nelaxim nemox neocold nephritogenic nephrologic nephropathia neral nerva nervit nervo nervz netocef netrobact nettacin neulite neumoxi
        neurabin neuroectoderm neuroligin neuronitis neuronopathic neuronopathy neurosecretion neurovit neury nexaparin nexpod nexum nflox nicarbazin
        nicotinamidase nifedipin nigro nikcold nilgesic nimcet nimeron nimlid nimpex nimujet nimuzit nipod niresulide nirflox nitraz nitrocin nitrocine
        nitrofix nitroimidazole nitrol nizoral nonadrenergic nonenamide nonoxynol noraxin normetadrenaline novaceft novanac noxica noxythiolin nuragab
        nutralox nyctanthes nycturia obestatin obezita occipitalis ococef ocovate octadecanamine octamol octiflox ocytocin odema odosin odoxim oenanthate
        oesophageally oflabid oflamax oflaset oflobit oflocom oflolyn oflomag oflomarc oflomik oflora ofloseen oflosen oflowind ofloxemm oflozen oftalmolosa
        ogestin ogestrel okaceph okavir olazep oligozoospermia olipod olmecer olmegard olnex olpin olypod olyzin omeflox omezet omflux omilaze omitel omnixim
        omoconazole omoxyl omprasol oncodevelopmental ondace ondigest onduro onexim onidol ontasyn onychocutaneous onychoosteodysplasia opimox optec
        opthomycin optimax optoacoustic oracip oracort oraflox orapod orazep orcet oreflox orifix oriflox orimol orispas oriwel orizee orizol ormol
        ornipressin ortisol osetril osoran osteochondral osteodystrophia osteopathia osteopetrosis osteum osule osustat otcol otflox oticin otolaryngologic
        otrivine overutilization oxaydo oxazine oxazoline oxazolone oxepin oxetaine oxfendazole oxicilin oxicojen oxidox oxilin oxolamine oxomax oxoreductase
        oxyamphetamine oxyde oxyethylene oxygenase oxytocic oxytoxin oxytropis oxytryptophan ozeflox ozitral ozolin pactorab palica palip palpitin pantab
        panten panthenol panthenyl pantip pantomax panton pantonol pantosun pantozec pantozit panzof paracentral paracetanal parakeratosis paramed paranorm
        paraoxon parapertussis parasitosis parasyp parathyrin parawal parawell parazan parazine paresthesia parietally paroxitin patellectomy pediarix
        pediatric pediculus pedunculated pelfix penicillic penicilloyl pensak pentasun penthiobarbital pentonex pentossan pentozed penzolin pepperminn
        percarbonate perforatum periacqueductal periaquaductal periarteritis pericardially pericarpium pericentriolar periciazine perigesic perimol perinal
        peritoneally peritraumatic pharcef pharxime phenazine phenbendasol phencita phenethylamine phenmetrazine phenopromin phenoterol phenoxyethyl phentanyl
        phenylbarbital phenylborate phenylenediamine phenylpro phenylpropyl phleomycin phloxine phonocardiography phosphamide phosphatidylinositide
        phosphonomycin phosphostigmine phototropin phytonadione phytosterol phytotherapy phytra picosulfurate piloric pincef pintop piopod pipenzolate
        piperazin piperazinyl pipercillin piperidin pipothiazine piptazone piracillin pircetam pirindopril pituitrin plantaris plasmacyte plasmacytic pleoptic
        pleurocentesis pleuroperitoneal podiatric podophyllin podox podoxil polvidone polycosanol polycystin polydnavirus polymerization polyprotein
        polysulfated polysulfide polysulphate pontocerebellar porokeratosis porphyra porphyrinogen posteroinferior posterolateralis postneonatal povidine
        pramipexol pramiverine pramosone prazocin preace precatheterization precobalin predmed prednacinolone prednazoline pregakon preganova prelin
        preneoplastic preotic pretec prevnar pridep priglim primacor prindolol procalamine procentra progaba progabide progastrin proladone prolan prolastin
        prolidine prometryne promol promycin promyelocyte propanil propanolol propanone propenyl propheniramine propynol propyperone propyphenazone prosac
        prosag prosartan prosec prostanoic protaminase protamone proteinopathy prothionamide prothrombinase protionamide protoporphyrinogen proxanol proxzol
        pseudomonal pseudomonic psidium psyorid pterygoideus pulpectomy pulvinal purpurea pyramidale pyramidalis pyranoid pyrenzepine pyridinol pyrimidone
        pyrocarbonate pyrogastrone pyrrocaine pyrrolidinone pyrrolomycin pyrus qinet qtripril quadracel quadrantanopsia quezo quina quinaldine quinogold
        quinolox quinoxin quinther qutin rabcare rabecil rabecure rabejol rabela rabemag rabemed rabenak rabepraz rabepress rabesel rabetis rabevix rabezac
        rabezil rabicure rabidiz rabimod rabipraz rabisim rabitos rabivix rabmac rabmak rabomac rabosec rabozec rabozip rabral rabsole rabvax racemethionine
        racestat radicularly radimox ralicef ramilace ramipiril ramizet rampril ranitidin rantec rapclav raspira raxcef raxitinib rayclav rayxone razep razole
        rebizole rebocare rebozole recaine recol recool recor recpar rectol recuff reflexa regastar regestrone regia regulan rehospitalization relceff relimet
        renally renol renolazine renowell reopres repolarization reskon resmethrin restilo restol resynchronization rether reticuloid retinally retino
        retinoate retinopathic retinyl retra retraflox retricef retrozole revacon revdox revera rexcef rezole rhamnoglucoside rheumatac rhinall rhinorrhea
        rhoxim rhynal riaceclo riamantadine riamet riazole ribosyltransferase ribovirin ricxone rifaxidin rifur rindopril rinflox rinomune riocort ripod ripro
        rithro ritodine ritomax robyzole rocefen rogaine rokcef rolimus rolomet romithrax ronicort ropoclav rorab rosact rosafe rosbest rosca roscon rosiva
        roslife rosomak rosostat rosuchol rosucord rosucort rosudac rosuday rosudeck rosudoc rosufid rosuka rosumark rosumax rosunex rosuq rosusin rosuvax
        rosuzen rosuzun rosybest roxadin roxef roxicodone roxigram roxim rozact rozavas rozcap rozday rozedoc rozley rozstyl rozucol rozugus rozve rrzole
        rubrospinal ruizole rukcef ruswas rycol ryfix ryvel ryzole rzole sacrococcygeus sacubitrilat safex safexime safixime saflox saframycin salfate
        salicina saliderm salvamet samcef sanbact sanceph sancet sandoglobulin sanmox sarcold sarcom sardom satlin satrin satromax satron saxon sazopride
        scariosus schistosomicide schizencephaly sclerally scleredema sclerodermia sclerodermic scleroedema sclerosant scolistin scytera sdamlo seagra sebren
        secam secef securoxim sedcef sedit seeflox seepan sefcit sefdin sefdox sefexim sefitum sefixim seflo seflox sefrox seftaaz sefurox sefzon segixime
        segmentum selenase selfate semimembranous semitendinous senac senace sencold senoflox sepodim septally septata septated septostomy septran septriaxone
        seradol serates sereflo serepax sernase serositis serotherapy serrova sertanil sertin servodol setglim sethro setral setro setrol sevast sevepime
        severt shiglim sialate sialis sialoadenitis siblocef sibofix sifotaxim sifzone signcold silcef siliq silocef silodozen siloprost siluri simethicone
        sincold sinocold sinomet sinorest sinucold sipron sirenomelia siscam sitapride sitostanol sitosteryl sitracare sitrotax sizonorm sizopride snocef
        sofcef sofit soflox solamin solfenacin solfresh solin solipred solocef someprazole sonamax soncet sonicef sopan sophora sophoridine sorextil sovert
        soviceft spacef spaflox sparfloxacin spasdic spasmonal spasmosil spinalisation spinalization spirolactone splenomegalic spnflox spondylisthesis
        spondylitic sprix stadin stalin stanazolol starlix stenflox sternix sterylsulfatase sthetic stofen stomatix stompraz streptolysin streptomyces
        streptonivicin streptothricin striatally strogen stromix strone subcarbonate subclavia subclavius subinternal submucosus subthalamus subungual sucral
        sugarmet sulbactum sulfadiamine sulfadimethyloxazole sulfamethoxypyrazine sulfamethylisoxazole sulfanilylurea sulfapyridazine sulfinate sulfonated
        sulformethoxine sulformetoxine sulfotransferase sulfuryl sulgiride sulperide sulphapyridin sulphapyridine sulphate sulphorthodimethoxine
        sulphotransferase sulpride sulpyrine sulthiame sumcef sunace sunate suncet suncold sunflox supant superactivity superfusion supime supraspinous
        suprasternal sutent svuroxim sycip sycline sycosis sycyp syfdox syflox symax symol synacold synaptosomal synarcin synesthesia synocin synovialis
        syntac syringomyelus syspar systamet syvir syzeron syzopride tacrolius tacxone tagmox takcef takzone talcy talimus talocin tamic tarfin tasylate
        tauramox taxcef taxim taxoid tazicin tazole tazomic tecentriq techcef tefix tegamox tegrital telcef telcer telcia telcon telexa telfost telimac
        telimed teliride telmavas telmeneed telmibrace telmicalm telmico telmifide telmiford telmikinz telmiko telmilace telmin telmirise telmisum telmit
        telmitac telmitech telmitek telmiten telmitop telmitor telmizen telodiencephalic telpin telshi telsiguard telsinex telso teltoss telvid telvis telviz
        telzaar telzir temcid temik temovate tendox tenevir tenex tenolol teoflox teraz terefin terfen terfenadin terfenidine terlypressin termax termipil
        terox terreus tersi tertroxin testicularly testotoxicosis tetraiodothyronine tetrakain tetrasilane texina thelmin thenoate theolate theophyllamine
        theophyllinate thioacetate thioguanine thiolactone thionex thiophosphamide thiosulfinate thiosulphinate thoracica thoter throid thrombasthenia
        thrombocytic thrombophlebitic throx thylox thyreotropin thyrid thyrod thyroxee thyroxinol thyrozin tiapride tibiale tibially tibiofemoral ticin
        tineazole tobia tocography tocophersolan todralazine tofix tolopar toltramax tolvad tomograph tomotherapy tomoxetin tomoxetine tompan tomudex tonex
        topacid topectomy topimax torclip torex torovirus torva tosiban tosylate tracheally trachelectomy tracrium tradjenta transamidase transamine
        transcarbamoylase transversalis trasic traumatology traxdol trecef treecef treponeme treponemic tretan tretten trexamic tribavirin tricef
        trichloromethiazide trichothecium tricinex tricuspidata trienbolone trifluopromazine trifluoridine trifluoroperazine trifluperazine trigaine
        triglyceridase trihydrochloride trihydrogen trimellitic trimethaphan trimethylene triphosphatase tritaz trocef troclosene troid trolactin tromantadine
        trombopag tromed trophamine tropicamet tropium trosef trovas troxim troycurium trucinex truepride trycef trydus trynox tryptomec trytin tucin tumcef
        tumodox tumor tycin tylosine tyrosin tyzone tzact udimox udoxyl ulcure ulnare ultaram ulticept ultramox ultraniche ulzero umbilicalis umikacin unicef
        unigesic unigra unixim unoprostone urbanization urethrally uribel uridin uriful uriren urise uritoin uritone urolusin uroxim ursodeoxycholate ursodiol
        ursolix urtinorm useflox uterone vaginil valon valprax valproyl valrate valtrax vanair vasodepressor vasopressinase vectorcardiography vedoxim velaxim
        velpride veltrox ventdox ventmax ventricularis ventricularly ventriol ventroposterior ventrox venula verion vermizole vertico vertigee vertigod
        vertigon vesiculitis vestibulum vexim vibramycin viktoclav vildamax vildaprime vilgus vinbarbital vinblastin vindclav vindesin vinelbine vinlid vintol
        viocef violaceus viromax visine vistaflox vistamethasone vitacef vitellin vitori vitrazole vitreus vivacef vocalization voclosporin voglibase
        vogliboss vogliboz voglidoze voglimark vogliter volibose volik volor voltaron vominull vorcef vorior voron vosafe vroace vzithromycin walnac wancold
        wartus welam welcet welchol welden weldrol wellcef wellcet wellzith welmycin welper weltan weltaz weltran welzith winocin winten wocaine woflox wokcef
        wooflox worclav wormix xalotin xeremal xerophyllum xilor ximclav ximin ximisef ximocef xinnova xitpram xpace xtram xylaxine xylitan xylonex xylopred
        xylotox xypod yevoclav yorab yozid zaclofen zacrol zafidol zaflox zartel zaxcef zaxef zazogesic zebrin zecef zecral zedinir zeepan zeethro zefax
        zefdinir zefim zefinac zefira zeflo zefoxim zefrox zeftis zefway zegra zelofenac zenac zenase zencet zencold zenmox zenocef zenotic zenox zentil
        zentran zepan zepine zepron zeptol zerofen zeroflam zeroflu zerotuss zesper zethro zexflam zfflox zflox zidium ziftaz ziftum zikcef zikem zilactin
        zilda zilide zilova zimelidine zinimet zipcin zipron zirlon zirtek zithran zithril zithrobact zithromycin zithroxin zivert zixif zofer zoflick zofran
        zofton zoldex zolid zolpride zolyn zomac zomet zoncet zonclav zonflox zonit zonkind zoomex zopan zophex zopime zoran zortec zostera zotaxime zoxymox
        zuclomiphene zulpride zunimox zybact zyflo zyflox zygomaticus zyloc zylomet zymoheal zynar zypsin zysafe zytax zythro
        """.split(whereSeparator: \.isWhitespace).map(String.init)
    }
}
