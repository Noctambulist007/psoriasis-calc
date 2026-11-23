"use client";

import { apiClient, getBackendImageUrl } from "@/lib/api-client";
import { detectDeviceInfo, fetchGeoLocationInfo } from "@/lib/device-info";
import {
  CheckCircleOutlined,
  CheckOutlined,
  DownloadOutlined,
  ExperimentOutlined,
  FilePdfOutlined,
  LeftOutlined,
  MedicineBoxOutlined,
  PieChartOutlined,
  QuestionCircleOutlined,
  RightOutlined,
  SafetyCertificateOutlined,
  UserOutlined,
} from "@ant-design/icons";
import {
  Alert,
  Badge,
  Button,
  Card,
  Col,
  Divider,
  Form,
  Input,
  InputNumber,
  Modal,
  Radio,
  Row,
  Select,
  Slider,
  Space,
  Steps,
  Switch,
  Table,
  Tabs,
  Tag,
  Typography,
  message,
} from "antd";
import { useEffect, useState } from "react";
import "../calculator.css";

const { Title, Text, Paragraph } = Typography;
const { Option } = Select;

interface ScoreImageRecord {
  id: string;
  title: string;
  category: string;
  score: number;
  imageUrl: string;
  description?: string;
}

interface FingerNapsiState {
  name: string;
  hand: "Left" | "Right";
  matrix: { A: boolean; B: boolean; C: boolean; D: boolean };
  bed: { E: boolean; F: boolean; G: boolean; H: boolean };
  matrixScore: number;
  bedScore: number;
  totalScore: number;
}

export default function PatientCalculatorPage() {
  const [currentStep, setCurrentStep] = useState(0);
  const [submitting, setSubmitting] = useState(false);
  const [scoreImages, setScoreImages] = useState<ScoreImageRecord[]>([]);
  const [createdAssessmentId, setCreatedAssessmentId] = useState<string | null>(
    null,
  );
  const [pdfBase64Data, setPdfBase64Data] = useState<string | null>(null);
  const [activeHelpModal, setActiveHelpModal] = useState<string | null>(null);
  const [floatingMinimized, setFloatingMinimized] = useState(false);

  // Load Score Images from Backend API
  useEffect(() => {
    const fetchImages = async () => {
      try {
        const res = await apiClient.get("/score-images");
        setScoreImages(res.data || []);
      } catch (err) {
        console.error("Failed to load score reference images", err);
      }
    };
    fetchImages();
  }, []);

  const erythemaImages = scoreImages.filter(
    (img) => img.category === "ERYTHEMA",
  );
  const scalingImages = scoreImages.filter((img) => img.category === "SCALING");
  const thicknessImages = scoreImages.filter(
    (img) => img.category === "THICKNESS",
  );
  const nailImages = scoreImages.filter((img) => img.category === "NAIL");
  const selectedNailImages = scoreImages.filter(
    (img) => img.category === "SELECTED_NAIL",
  );

  // Step 1: Patient Info & BSA State (Clean Zero Start)
  const [patientName, setPatientName] = useState("");
  const [patientMobile, setPatientMobile] = useState("");
  const [patientAge, setPatientAge] = useState<number | undefined>(undefined);
  const [patientSex, setPatientSex] = useState<"Male" | "Female">("Male");
  const [previousTreatments, setPreviousTreatments] = useState<string[]>([]);

  const [bsaHead, setBsaHead] = useState(0);
  const [bsaTrunk, setBsaTrunk] = useState(0);
  const [bsaArms, setBsaArms] = useState(0);
  const [bsaLegs, setBsaLegs] = useState(0);

  const totalBsa = parseFloat(
    (
      (bsaHead * 0.1 + bsaTrunk * 0.3 + bsaArms * 0.2 + bsaLegs * 0.4) *
      100
    ).toFixed(1),
  );

  // Step 2: Image-Based PASI State (Clean Zero Start)
  const [pasiHeadE, setPasiHeadE] = useState(0);
  const [pasiHeadS, setPasiHeadS] = useState(0);
  const [pasiHeadT, setPasiHeadT] = useState(0);
  const [pasiHeadA, setPasiHeadA] = useState(0);

  const [pasiTrunkE, setPasiTrunkE] = useState(0);
  const [pasiTrunkS, setPasiTrunkS] = useState(0);
  const [pasiTrunkT, setPasiTrunkT] = useState(0);
  const [pasiTrunkA, setPasiTrunkA] = useState(0);

  const [pasiArmsE, setPasiArmsE] = useState(0);
  const [pasiArmsS, setPasiArmsS] = useState(0);
  const [pasiArmsT, setPasiArmsT] = useState(0);
  const [pasiArmsA, setPasiArmsA] = useState(0);

  const [pasiLegsE, setPasiLegsE] = useState(0);
  const [pasiLegsS, setPasiLegsS] = useState(0);
  const [pasiLegsT, setPasiLegsT] = useState(0);
  const [pasiLegsA, setPasiLegsA] = useState(0);

  const subtotalHead = parseFloat(
    ((pasiHeadE + pasiHeadS + pasiHeadT) * pasiHeadA * 0.1).toFixed(1),
  );
  const subtotalTrunk = parseFloat(
    ((pasiTrunkE + pasiTrunkS + pasiTrunkT) * pasiTrunkA * 0.3).toFixed(1),
  );
  const subtotalArms = parseFloat(
    ((pasiArmsE + pasiArmsS + pasiArmsT) * pasiArmsA * 0.2).toFixed(1),
  );
  const subtotalLegs = parseFloat(
    ((pasiLegsE + pasiLegsS + pasiLegsT) * pasiLegsA * 0.4).toFixed(1),
  );

  const totalPasi = parseFloat(
    (subtotalHead + subtotalTrunk + subtotalArms + subtotalLegs).toFixed(2),
  );
  const pasi50 = parseFloat((totalPasi * 0.5).toFixed(2));
  const pasi75 = parseFloat((totalPasi * 0.25).toFixed(2));
  const pasi90 = parseFloat((totalPasi * 0.1).toFixed(2));

  // Step 3: NAPSI 10-Finger State (Clean Zero Start)
  const initialFingers: FingerNapsiState[] = [
    {
      name: "Left Thumb",
      hand: "Left",
      matrix: { A: false, B: false, C: false, D: false },
      bed: { E: false, F: false, G: false, H: false },
      matrixScore: 0,
      bedScore: 0,
      totalScore: 0,
    },
    {
      name: "Left Index",
      hand: "Left",
      matrix: { A: false, B: false, C: false, D: false },
      bed: { E: false, F: false, G: false, H: false },
      matrixScore: 0,
      bedScore: 0,
      totalScore: 0,
    },
    {
      name: "Left Middle",
      hand: "Left",
      matrix: { A: false, B: false, C: false, D: false },
      bed: { E: false, F: false, G: false, H: false },
      matrixScore: 0,
      bedScore: 0,
      totalScore: 0,
    },
    {
      name: "Left Ring",
      hand: "Left",
      matrix: { A: false, B: false, C: false, D: false },
      bed: { E: false, F: false, G: false, H: false },
      matrixScore: 0,
      bedScore: 0,
      totalScore: 0,
    },
    {
      name: "Left Little",
      hand: "Left",
      matrix: { A: false, B: false, C: false, D: false },
      bed: { E: false, F: false, G: false, H: false },
      matrixScore: 0,
      bedScore: 0,
      totalScore: 0,
    },
    {
      name: "Right Thumb",
      hand: "Right",
      matrix: { A: false, B: false, C: false, D: false },
      bed: { E: false, F: false, G: false, H: false },
      matrixScore: 0,
      bedScore: 0,
      totalScore: 0,
    },
    {
      name: "Right Index",
      hand: "Right",
      matrix: { A: false, B: false, C: false, D: false },
      bed: { E: false, F: false, G: false, H: false },
      matrixScore: 0,
      bedScore: 0,
      totalScore: 0,
    },
    {
      name: "Right Middle",
      hand: "Right",
      matrix: { A: false, B: false, C: false, D: false },
      bed: { E: false, F: false, G: false, H: false },
      matrixScore: 0,
      bedScore: 0,
      totalScore: 0,
    },
    {
      name: "Right Ring",
      hand: "Right",
      matrix: { A: false, B: false, C: false, D: false },
      bed: { E: false, F: false, G: false, H: false },
      matrixScore: 0,
      bedScore: 0,
      totalScore: 0,
    },
    {
      name: "Right Little",
      hand: "Right",
      matrix: { A: false, B: false, C: false, D: false },
      bed: { E: false, F: false, G: false, H: false },
      matrixScore: 0,
      bedScore: 0,
      totalScore: 0,
    },
  ];

  const [fingersData, setFingersData] =
    useState<FingerNapsiState[]>(initialFingers);
  const [selectedFingerIdx, setSelectedFingerIdx] = useState<number>(0);

  const totalNapsi = fingersData.reduce((acc, f) => acc + f.totalScore, 0);

  const handleToggleQuadrant = (
    fingerIdx: number,
    type: "matrix" | "bed",
    code: string,
  ) => {
    const updated = [...fingersData];
    const finger = { ...updated[fingerIdx] };
    if (type === "matrix") {
      finger.matrix = {
        ...finger.matrix,
        [code]: !finger.matrix[code as keyof typeof finger.matrix],
      };
    } else {
      finger.bed = {
        ...finger.bed,
        [code]: !finger.bed[code as keyof typeof finger.bed],
      };
    }

    const mCount = Object.values(finger.matrix).filter(Boolean).length;
    const bCount = Object.values(finger.bed).filter(Boolean).length;
    finger.matrixScore = mCount;
    finger.bedScore = bCount;
    finger.totalScore = mCount + bCount;

    updated[fingerIdx] = finger;
    setFingersData(updated);
  };

  const getNailPartImg = (partNumber: number, isSelected: boolean) => {
    if (isSelected) {
      const selObj = selectedNailImages.find((i) => i.score === partNumber);
      if (selObj?.imageUrl) return getBackendImageUrl(selObj.imageUrl);
      return getBackendImageUrl(
        `/res/assets/selected_nail/selected_nail${partNumber}.png`,
      );
    } else {
      const nailObj = nailImages.find((i) => i.score === partNumber);
      if (nailObj?.imageUrl) return getBackendImageUrl(nailObj.imageUrl);
      return getBackendImageUrl(`/res/assets/nail/nail${partNumber}.png`);
    }
  };

  const getFingerAnatomicalImage = (index: number) => {
    const fingerNum = (index % 5) + 1;
    const fingerNames = ["thumb", "index", "middle", "ring", "pinky"];
    const foundInDb = scoreImages.find(
      (img) => img.category === "FINGER" && img.score === fingerNum,
    );
    if (foundInDb?.imageUrl) {
      return getBackendImageUrl(foundInDb.imageUrl);
    }
    return getBackendImageUrl(
      `/res/assets/finger/finger-${fingerNum}-${fingerNames[index % 5]}.jpeg`,
    );
  };

  const currentFinger = fingersData[selectedFingerIdx];

  // Step 4: 13 AEDV Comorbidities State (Clean Start)
  const [weightKg, setWeightKg] = useState(70);
  const [heightCm, setHeightCm] = useState(170);
  const bmi = parseFloat((weightKg / Math.pow(heightCm / 100, 2)).toFixed(1));

  // 1. Psoriatic Arthritis
  const [psaTreated, setPsaTreated] = useState(false);
  const [psaPeripheralPain, setPsaPeripheralPain] = useState(false);
  const [psaAxialPain, setPsaAxialPain] = useState(false);
  const [psaEnthesitis, setPsaEnthesitis] = useState(false);
  const [psaDactylitis, setPsaDactylitis] = useState(false);

  // 2. Obesity
  const [abdominalPerimeter, setAbdominalPerimeter] = useState("< 80");
  const [obesityTreated, setObesityTreated] = useState(false);

  // 3. Blood Pressure
  const [sbpSelect, setSbpSelect] = useState("< 130");
  const [dbpSelect, setDbpSelect] = useState("< 85");
  const [htaTreated, setHtaTreated] = useState(false);

  // 4. Dyslipidemia
  const [totalCholHigh, setTotalCholHigh] = useState(false);
  const [hypercholTreated, setHypercholTreated] = useState(false);
  const [ldlSelect, setLdlSelect] = useState("< 70");
  const [hdlSelect, setHdlSelect] = useState("> 50");
  const [triglyceridesSelect, setTriglyceridesSelect] = useState("< 150");
  const [cvdIschemic, setCvdIschemic] = useState(false);
  const [cvdCerebrovascular, setCvdCerebrovascular] = useState(false);
  const [cvdPeripheral, setCvdPeripheral] = useState(false);
  const [cvdKidney, setCvdKidney] = useState(false);
  const [cvdRiskCat, setCvdRiskCat] = useState("Low risk");

  // 5. Glycemia
  const [hba1cSelect, setHba1cSelect] = useState("< 5.7%");
  const [fastingGlycemiaSelect, setFastingGlycemiaSelect] = useState("< 100");
  const [plasmaGlucoseHigh, setPlasmaGlucoseHigh] = useState(false);
  const [diabetesSymptoms, setDiabetesSymptoms] = useState(false);
  const [dmTreated, setDmTreated] = useState(false);

  // 6. Metabolic Syndrome
  const [metabolicTreated, setMetabolicTreated] = useState(false);

  // 7. Alcohol & Tobacco
  const [alcoholCage, setAlcoholCage] = useState(false);
  const [smokerType, setSmokerType] = useState("Non-smoking");

  // 8. Anxiety / Depression
  const [mentalTreated, setMentalTreated] = useState(false);
  const [hadsAnxietyHigh, setHadsAnxietyHigh] = useState(false);
  const [hadsDepressionSelect, setHadsDepressionSelect] = useState("< 8");
  const [suicideIdeas, setSuicideIdeas] = useState(false);

  // 9. Neoplasia
  const [cancerTreated, setCancerTreated] = useState(false);
  const [cancerSuspicion, setCancerSuspicion] = useState(false);

  // 10. Fatty Liver
  const [nafldTreated, setNafldTreated] = useState(false);
  const [liverEnzymesChanged, setLiverEnzymesChanged] = useState(false);
  const [steatosisEcho, setSteatosisEcho] = useState(false);

  // 11. IBD
  const [ibdTreated, setIbdTreated] = useState(false);
  const [ibdChronicDiarrhea, setIbdChronicDiarrhea] = useState(false);
  const [ibdBloodStool, setIbdBloodStool] = useState(false);
  const [ibdRectalPain, setIbdRectalPain] = useState(false);
  const [ibdUrgency, setIbdUrgency] = useState(false);
  const [ibdTenesmus, setIbdTenesmus] = useState(false);
  const [ibdCramps, setIbdCramps] = useState(false);

  // 12. Kidney Disease
  const [acrSelect, setAcrSelect] = useState("< 30");
  const [gfrLow, setGfrLow] = useState(false);
  const [kidneyTreated, setKidneyTreated] = useState(false);

  // Render Image Selector Component for PASI Signs
  const renderPasiImageSelector = (
    label: string,
    currentValue: number,
    onChange: (val: number) => void,
    categoryImages: ScoreImageRecord[],
  ) => {
    return (
      <div style={{ marginBottom: 20 }}>
        <div
          className="pasi-selector-header"
          style={{
            display: "flex",
            justifyContent: "space-between",
            alignItems: "center",
            marginBottom: 8,
            gap: 12,
            flexWrap: "wrap",
          }}
        >
          <Text strong style={{ fontSize: 14 }}>
            {label}:{" "}
            <Tag color={currentValue === 0 ? "default" : "blue"}>
              Grade {currentValue}
            </Tag>
          </Text>
          <Slider
            min={0}
            max={4}
            value={currentValue}
            onChange={onChange}
            className="pasi-selector-slider"
            style={{ width: 140, margin: "0 8px" }}
          />
        </div>

        <Row gutter={[8, 8]}>
          {/* Grade 0 Card */}
          <Col xs={12} sm={4} key="grade-0" className="pasi-grade-card-col">
            <div
              className="interactive-hover-card pasi-grade-card"
              onClick={() => onChange(0)}
              style={{
                border:
                  currentValue === 0
                    ? "2px solid #1677ff"
                    : "1px solid #e2dcd5",
                borderRadius: 6,
                padding: 6,
                cursor: "pointer",
                textAlign: "center",
                backgroundColor: currentValue === 0 ? "#e6f7ff" : "#fafafa",
                height: 110,
                display: "flex",
                flexDirection: "column",
                justifyContent: "center",
                alignItems: "center",
                position: "relative",
              }}
            >
              {currentValue === 0 && (
                <div style={{ position: "absolute", top: 4, right: 4 }}>
                  <Badge
                    count={
                      <CheckOutlined style={{ color: "#fff", fontSize: 10 }} />
                    }
                    style={{ backgroundColor: "#1677ff" }}
                  />
                </div>
              )}
              <Text
                strong
                style={{ color: currentValue === 0 ? "#1677ff" : "#555" }}
              >
                Grade 0
              </Text>
              <Text type="secondary" style={{ fontSize: 11 }}>
                Clear / Normal
              </Text>
            </div>
          </Col>

          {/* Grades 1 to 4 Image Cards */}
          {[1, 2, 3, 4].map((grade) => {
            const imgObj = categoryImages.find((i) => i.score === grade);
            const isSelected = currentValue === grade;
            const fallbackCat =
              categoryImages[0]?.category.toLowerCase() || "erythema";
            const fallbackUrl = `/res/assets/${fallbackCat}/${fallbackCat}${grade}.jpg`;
            const displayUrl = getBackendImageUrl(
              imgObj?.imageUrl || fallbackUrl,
            );

            return (
              <Col
                xs={12}
                sm={5}
                key={`grade-${grade}`}
                className="pasi-grade-card-col"
              >
                <div
                  className="interactive-hover-card"
                  onClick={() => onChange(grade)}
                  style={{
                    border: isSelected
                      ? "2px solid #1677ff"
                      : "1px solid #e2dcd5",
                    borderRadius: 6,
                    padding: 4,
                    cursor: "pointer",
                    backgroundColor: isSelected ? "#e6f7ff" : "#fff",
                    textAlign: "center",
                    position: "relative",
                    transition: "all 0.2s",
                  }}
                >
                  {isSelected && (
                    <div
                      style={{
                        position: "absolute",
                        top: 4,
                        right: 4,
                        zIndex: 10,
                      }}
                    >
                      <Badge
                        count={
                          <CheckOutlined
                            style={{ color: "#fff", fontSize: 10 }}
                          />
                        }
                        style={{ backgroundColor: "#1677ff" }}
                      />
                    </div>
                  )}
                  <div
                    style={{
                      height: 85,
                      overflow: "hidden",
                      borderRadius: 4,
                      marginBottom: 4,
                      background: "#f5f5f5",
                      display: "flex",
                      alignItems: "center",
                      justifyContent: "center",
                    }}
                  >
                    <img
                      src={displayUrl}
                      alt={`Grade ${grade}`}
                      style={{
                        maxWidth: "100%",
                        maxHeight: "100%",
                        objectFit: "contain",
                      }}
                      onError={(e: any) => {
                        e.target.onerror = null;
                        e.target.src =
                          "https://via.placeholder.com/100x85?text=Grade+" +
                          grade;
                      }}
                    />
                  </div>

                  <Text
                    strong
                    style={{
                      fontSize: 12,
                      display: "block",
                      color: isSelected ? "#1677ff" : "#333",
                    }}
                  >
                    Grade {grade}
                  </Text>
                </div>
              </Col>
            );
          })}
        </Row>
      </div>
    );
  };

  // Submit assessment & create report PDF
  const handleCalculateAndSave = async () => {
    setSubmitting(true);
    try {
      // 1. Initialize guest session (POST /api/v1/guest/start)
      const deviceInfo = detectDeviceInfo();
      const geoLocation = await fetchGeoLocationInfo();
      const sessionRes = await apiClient.post("/guest/start", {
        deviceInfo,
        geoLocation,
      });
      const sessionId = sessionRes.data.sessionId || sessionRes.data.id;

      // 2. Submit calculation payload matching backend CalculateGuestDto
      const payload = {
        sessionId,
        generatePdf: true,
        patientName: patientName || undefined,
        patientMobile: patientMobile || undefined,
        patientGender: patientSex,
        previousTreatments: previousTreatments.length > 0 ? previousTreatments : undefined,
        saveToDb: true, // Save to DB so admin users can see patient, assessment & report data
        bsa: {
          head: bsaHead,
          trunk: bsaTrunk,
          arms: bsaArms,
          legs: bsaLegs,
        },
        pasi: {
          head: {
            erythema: pasiHeadE,
            induration: pasiHeadT,
            desquamation: pasiHeadS,
            areaScore: pasiHeadA,
          },
          trunk: {
            erythema: pasiTrunkE,
            induration: pasiTrunkT,
            desquamation: pasiTrunkS,
            areaScore: pasiTrunkA,
          },
          arms: {
            erythema: pasiArmsE,
            induration: pasiArmsT,
            desquamation: pasiArmsS,
            areaScore: pasiArmsA,
          },
          legs: {
            erythema: pasiLegsE,
            induration: pasiLegsT,
            desquamation: pasiLegsS,
            areaScore: pasiLegsA,
          },
        },
        napsi: {
          nails: fingersData.map((f, idx) => ({
            fingerIndex: idx + 1,
            totalScore: f.totalScore,
            matrix: f.matrix,
            bed: f.bed,
          })),
        },
        comorbidities: {
          sex: patientSex,
          weightKg,
          heightCm,
          bmi,
          sbp:
            sbpSelect === "PAS ≥ 140"
              ? 145
              : sbpSelect === "130 ≤ PAS < 140"
                ? 135
                : 120,
          dbp:
            dbpSelect === "PAD ≥ 90"
              ? 95
              : dbpSelect === "85 ≤ PAD < 90"
                ? 88
                : 80,
          jointPain:
            psaPeripheralPain || psaAxialPain || psaEnthesitis || psaDactylitis,
          psaTreated,
          psaPeripheralPain,
          psaAxialPain,
          psaEnthesitis,
          psaDactylitis,
          abdominalPerimeter,
          obesityTreated,
          sbpSelect,
          dbpSelect,
          htaTreated,
          totalCholHigh,
          hypercholTreated,
          ldlSelect,
          hdlSelect,
          triglyceridesSelect,
          cvdRiskCat,
          cvdIschemic,
          cvdCerebrovascular,
          cvdPeripheral,
          cvdKidney,
          hba1cSelect,
          fastingGlycemiaSelect,
          plasmaGlucoseHigh,
          diabetesSymptoms,
          dmTreated,
          metabolicTreated,
          alcoholCage,
          smokerType,
          mentalTreated,
          hadsAnxietyHigh,
          hadsDepressionSelect,
          suicideIdeas,
          cancerTreated,
          cancerSuspicion,
          nafldTreated,
          liverEnzymesChanged,
          steatosisEcho,
          ibdTreated,
          ibdChronicDiarrhea,
          ibdBloodStool,
          ibdRectalPain,
          ibdUrgency,
          ibdTenesmus,
          ibdCramps,
          acrSelect,
          gfrLow,
          kidneyTreated,
        },
      };

      const res = await apiClient.post("/calculate", payload);
      setCreatedAssessmentId(
        res.data.id || res.data.assessmentId || `GUEST-${Date.now()}`,
      );
      if (res.data.pdfBase64) {
        setPdfBase64Data(res.data.pdfBase64);
      }
      message.success("Clinical evaluation successfully calculated!");
      setCurrentStep(4); // Move to Step 5 Report
    } catch (err: any) {
      console.error(err);
      message.error(
        err.response?.data?.message ||
          "Failed to complete evaluation calculation",
      );
    } finally {
      setSubmitting(false);
    }
  };

  const handleDownloadPdf = async () => {
    if (pdfBase64Data) {
      const link = document.createElement("a");
      link.href = `data:application/pdf;base64,${pdfBase64Data}`;
      link.download = `psoriasis_evaluation_report_${Date.now()}.pdf`;
      link.click();
      return;
    }
    if (!createdAssessmentId) {
      message.warning("Please run calculation to generate PDF report");
      return;
    }
    try {
      window.open(
        `http://localhost:3000/api/v1/reports/${createdAssessmentId}/pdf`,
        "_blank",
      );
    } catch (err) {
      message.error("Failed to open PDF report stream");
    }
  };

  const steps = [
    { title: `Patient & BSA (${totalBsa}%)`, icon: <UserOutlined /> },
    { title: `PASI (${totalPasi.toFixed(1)})`, icon: <ExperimentOutlined /> },
    { title: `NAPSI (${totalNapsi}/80)`, icon: <MedicineBoxOutlined /> },
    {
      title: `Comorbidities (BMI ${bmi})`,
      icon: <SafetyCertificateOutlined />,
    },
    { title: "Evaluation Report", icon: <FilePdfOutlined /> },
  ];

  return (
    <div className="calc-page-root" style={{ paddingBottom: 60 }}>
      {/* Stepper Header */}
      <Card style={{ marginBottom: 24, borderColor: "#e2dcd5" }}>
        <Steps
          current={currentStep}
          onChange={(step) => setCurrentStep(step)}
          items={steps.map((s) => ({ title: s.title, icon: s.icon }))}
        />
      </Card>

      <Form layout="vertical">
        {/* ================= STEP 1: PATIENT INFO & BSA ================= */}
        {currentStep === 0 && (
          <div key="step-panel-0" className="calc-step-container">
            <Card
              title="Step 1: Patient Demographics & Body Surface Area (BSA)"
              style={{ borderColor: "#e2dcd5" }}
            >
              <Row gutter={16}>
                <Col xs={24} md={6}>
                  <Form.Item label="Patient Name (Optional)">
                    <Input
                      placeholder="Enter patient name..."
                      value={patientName}
                      onChange={(e) => setPatientName(e.target.value)}
                    />
                  </Form.Item>
                </Col>
                <Col xs={24} md={6}>
                  <Form.Item label="Mobile Number / ID (Optional)">
                    <Input
                      placeholder="e.g. +1234567890"
                      value={patientMobile}
                      onChange={(e) => setPatientMobile(e.target.value)}
                    />
                  </Form.Item>
                </Col>
                <Col xs={24} md={6}>
                  <Form.Item label="Patient Sex">
                    <Select
                      value={patientSex}
                      onChange={(v) => setPatientSex(v)}
                    >
                      <Option value="Male">Male</Option>
                      <Option value="Female">Female</Option>
                    </Select>
                  </Form.Item>
                </Col>
                <Col xs={24} md={6}>
                  <Form.Item label="Age (Years)">
                    <InputNumber
                      min={1}
                      max={120}
                      style={{ width: "100%" }}
                      placeholder="Age"
                      value={patientAge}
                      onChange={(v) => setPatientAge(v || undefined)}
                    />
                  </Form.Item>
                </Col>
                <Col xs={24} md={12}>
                  <Form.Item label="Previous Treatment (Multi-Choice)">
                    <Select
                      mode="multiple"
                      placeholder="Select previous treatments"
                      value={previousTreatments}
                      onChange={(v) => setPreviousTreatments(v)}
                      allowClear
                      options={[
                        { label: 'Topical', value: 'Topical' },
                        { label: 'Systemic', value: 'Systemic' },
                        { label: 'Biologic', value: 'Biologic' },
                      ]}
                    />
                  </Form.Item>
                </Col>
              </Row>

              <Divider orientation="left">
                Regional Body Surface Area (BSA) Input
              </Divider>

              <Row gutter={[24, 24]}>
                <Col xs={24} md={12}>
                  <Card
                    size="small"
                    title="Head & Neck (Weight: 10%)"
                    style={{ background: "#fcfaf8" }}
                  >
                    <Slider
                      min={0}
                      max={1}
                      step={0.01}
                      value={bsaHead}
                      onChange={(v) => setBsaHead(v)}
                    />
                    <Text strong>
                      {(bsaHead * 100).toFixed(0)}% of region (
                      {(bsaHead * 10).toFixed(1)}% total BSA)
                    </Text>
                  </Card>
                </Col>

                <Col xs={24} md={12}>
                  <Card
                    size="small"
                    title="Trunk & Groin (Weight: 30%)"
                    style={{ background: "#fcfaf8" }}
                  >
                    <Slider
                      min={0}
                      max={1}
                      step={0.01}
                      value={bsaTrunk}
                      onChange={(v) => setBsaTrunk(v)}
                    />
                    <Text strong>
                      {(bsaTrunk * 100).toFixed(0)}% of region (
                      {(bsaTrunk * 30).toFixed(1)}% total BSA)
                    </Text>
                  </Card>
                </Col>

                <Col xs={24} md={12}>
                  <Card
                    size="small"
                    title="Upper Limbs / Arms (Weight: 20%)"
                    style={{ background: "#fcfaf8" }}
                  >
                    <Slider
                      min={0}
                      max={1}
                      step={0.01}
                      value={bsaArms}
                      onChange={(v) => setBsaArms(v)}
                    />
                    <Text strong>
                      {(bsaArms * 100).toFixed(0)}% of region (
                      {(bsaArms * 20).toFixed(1)}% total BSA)
                    </Text>
                  </Card>
                </Col>

                <Col xs={24} md={12}>
                  <Card
                    size="small"
                    title="Lower Limbs / Legs & Buttocks (Weight: 40%)"
                    style={{ background: "#fcfaf8" }}
                  >
                    <Slider
                      min={0}
                      max={1}
                      step={0.01}
                      value={bsaLegs}
                      onChange={(v) => setBsaLegs(v)}
                    />
                    <Text strong>
                      {(bsaLegs * 100).toFixed(0)}% of region (
                      {(bsaLegs * 40).toFixed(1)}% total BSA)
                    </Text>
                  </Card>
                </Col>
              </Row>

              <div
                style={{
                  textAlign: "center",
                  padding: 16,
                  background: totalBsa > 10 ? "#fff2f0" : "#f6ffed",
                  borderRadius: 8,
                  marginTop: 24,
                  border:
                    totalBsa > 10 ? "1px solid #ffccc7" : "1px solid #b7eb8f",
                }}
              >
                <Text type="secondary">
                  Total Calculated Body Surface Area (BSA)
                </Text>
                <Title
                  level={2}
                  style={{
                    margin: "4px 0",
                    color: totalBsa > 10 ? "#d9534f" : "#5cb85c",
                  }}
                >
                  {totalBsa}% BSA
                </Title>
                <Tag
                  color={totalBsa > 10 ? "red" : "green"}
                  style={{ fontSize: 14, padding: "4px 12px" }}
                >
                  {totalBsa > 10
                    ? "Severe Psoriasis (>10% BSA Cutoff Met)"
                    : "Mild / Moderate Psoriasis"}
                </Tag>
              </div>
            </Card>
          </div>
        )}

        {/* ================= STEP 2: IMAGE-BASED PASI EVALUATOR ================= */}
        {currentStep === 1 && (
          <div key="step-panel-1" className="calc-step-container">
            <Card
              title="Step 2: Psoriasis Area and Severity Index (PASI) - Image-Based Scoring"
              style={{ borderColor: "#e2dcd5" }}
            >
              <Alert
                message={`Current Total PASI Score: ${totalPasi.toFixed(2)}`}
                description="Click on any reference image grade below (or use the slider) to select severity for Erythema (Redness), Induration (Thickness), and Desquamation (Scaling)."
                type="warning"
                showIcon
                style={{ marginBottom: 20 }}
              />

              <Tabs
                defaultActiveKey="head"
                items={[
                  {
                    key: "head",
                    label: "Head & Neck (10% Weight)",
                    children: (
                      <div>
                        {renderPasiImageSelector(
                          "Erythema (Redness)",
                          pasiHeadE,
                          setPasiHeadE,
                          erythemaImages,
                        )}
                        {renderPasiImageSelector(
                          "Induration (Thickness)",
                          pasiHeadT,
                          setPasiHeadT,
                          thicknessImages,
                        )}
                        {renderPasiImageSelector(
                          "Desquamation (Scaling)",
                          pasiHeadS,
                          setPasiHeadS,
                          scalingImages,
                        )}

                        <Row
                          align="middle"
                          className="pasi-area-row"
                          style={{ marginTop: 16 }}
                        >
                          <Col xs={24} sm={12}>
                            <Text strong>Head Area Score (0 to 6):</Text>
                          </Col>
                          <Col xs={24} sm={12}>
                            <Slider
                              min={0}
                              max={6}
                              value={pasiHeadA}
                              onChange={setPasiHeadA}
                              marks={{
                                0: "0",
                                1: "<10%",
                                2: "29%",
                                3: "49%",
                                4: "69%",
                                5: "89%",
                                6: "100%",
                              }}
                            />
                          </Col>
                        </Row>
                      </div>
                    ),
                  },
                  {
                    key: "trunk",
                    label: "Trunk & Groins (30% Weight)",
                    children: (
                      <div>
                        {renderPasiImageSelector(
                          "Erythema (Redness)",
                          pasiTrunkE,
                          setPasiTrunkE,
                          erythemaImages,
                        )}
                        {renderPasiImageSelector(
                          "Induration (Thickness)",
                          pasiTrunkT,
                          setPasiTrunkT,
                          thicknessImages,
                        )}
                        {renderPasiImageSelector(
                          "Desquamation (Scaling)",
                          pasiTrunkS,
                          setPasiTrunkS,
                          scalingImages,
                        )}

                        <Row
                          align="middle"
                          className="pasi-area-row"
                          style={{ marginTop: 16 }}
                        >
                          <Col xs={24} sm={12}>
                            <Text strong>Trunk Area Score (0 to 6):</Text>
                          </Col>
                          <Col xs={24} sm={12}>
                            <Slider
                              min={0}
                              max={6}
                              value={pasiTrunkA}
                              onChange={setPasiTrunkA}
                              marks={{
                                0: "0",
                                1: "<10%",
                                2: "29%",
                                3: "49%",
                                4: "69%",
                                5: "89%",
                                6: "100%",
                              }}
                            />
                          </Col>
                        </Row>
                      </div>
                    ),
                  },
                  {
                    key: "arms",
                    label: "Upper Extremities / Arms (20% Weight)",
                    children: (
                      <div>
                        {renderPasiImageSelector(
                          "Erythema (Redness)",
                          pasiArmsE,
                          setPasiArmsE,
                          erythemaImages,
                        )}
                        {renderPasiImageSelector(
                          "Induration (Thickness)",
                          pasiArmsT,
                          setPasiArmsT,
                          thicknessImages,
                        )}
                        {renderPasiImageSelector(
                          "Desquamation (Scaling)",
                          pasiArmsS,
                          setPasiArmsS,
                          scalingImages,
                        )}

                        <Row
                          align="middle"
                          className="pasi-area-row"
                          style={{ marginTop: 16 }}
                        >
                          <Col xs={24} sm={12}>
                            <Text strong>Arms Area Score (0 to 6):</Text>
                          </Col>
                          <Col xs={24} sm={12}>
                            <Slider
                              min={0}
                              max={6}
                              value={pasiArmsA}
                              onChange={setPasiArmsA}
                              marks={{
                                0: "0",
                                1: "<10%",
                                2: "29%",
                                3: "49%",
                                4: "69%",
                                5: "89%",
                                6: "100%",
                              }}
                            />
                          </Col>
                        </Row>
                      </div>
                    ),
                  },
                  {
                    key: "legs",
                    label: "Lower Extremities / Legs (40% Weight)",
                    children: (
                      <div>
                        {renderPasiImageSelector(
                          "Erythema (Redness)",
                          pasiLegsE,
                          setPasiLegsE,
                          erythemaImages,
                        )}
                        {renderPasiImageSelector(
                          "Induration (Thickness)",
                          pasiLegsT,
                          setPasiLegsT,
                          thicknessImages,
                        )}
                        {renderPasiImageSelector(
                          "Desquamation (Scaling)",
                          pasiLegsS,
                          setPasiLegsS,
                          scalingImages,
                        )}

                        <Row
                          align="middle"
                          className="pasi-area-row"
                          style={{ marginTop: 16 }}
                        >
                          <Col xs={24} sm={12}>
                            <Text strong>Legs Area Score (0 to 6):</Text>
                          </Col>
                          <Col xs={24} sm={12}>
                            <Slider
                              min={0}
                              max={6}
                              value={pasiLegsA}
                              onChange={setPasiLegsA}
                              marks={{
                                0: "0",
                                1: "<10%",
                                2: "29%",
                                3: "49%",
                                4: "69%",
                                5: "89%",
                                6: "100%",
                              }}
                            />
                          </Col>
                        </Row>
                      </div>
                    ),
                  },
                ]}
              />
            </Card>
          </div>
        )}

        {/* ================= STEP 3: NAPSI 10-NAILS EVALUATOR ================= */}
        {currentStep === 2 && (
          <div key="step-panel-2" className="calc-step-container">
            <Card
              title="Step 3: Nail Psoriasis Severity Index (NAPSI) 10-Nails Evaluator"
              style={{ borderColor: "#e2dcd5" }}
            >
              <Alert
                message={`Current Total NAPSI Score: ${totalNapsi} / 80 Points (Target 75% Reduction: ${(totalNapsi * 0.25).toFixed(1)})`}
                type="info"
                showIcon
                style={{ marginBottom: 20 }}
              />

              <Row gutter={[24, 24]}>
                {/* Left Column: Visual 10-Finger Selector */}
                <Col xs={24} lg={11}>
                  <Card
                    type="inner"
                    title="10-Nails Visual Selector (Select finger to evaluate)"
                  >
                    <Title
                      level={5}
                      style={{ marginBottom: 12, color: "#1677ff" }}
                    >
                      Left Hand Nails
                    </Title>
                    <Row gutter={[8, 8]} style={{ marginBottom: 20 }}>
                      {fingersData.slice(0, 5).map((f, idx) => {
                        const isSelected = selectedFingerIdx === idx;
                        const fingerAnatomicalImg =
                          getFingerAnatomicalImage(idx);
                        const s = f.totalScore;
                        let grade = 0;
                        if (s >= 7) grade = 4;
                        else if (s >= 5) grade = 3;
                        else if (s >= 3) grade = 2;
                        else if (s >= 1) grade = 1;

                        return (
                          <Col
                            span={4}
                            key={idx}
                            className="napsi-finger-col"
                            style={{ flex: "1 0 19%", minWidth: 95 }}
                          >
                            <div
                              className={`interactive-hover-card ${isSelected ? "finger-card-active" : ""}`}
                              onClick={() => setSelectedFingerIdx(idx)}
                              style={{
                                border: isSelected
                                  ? "2px solid #1677ff"
                                  : f.totalScore > 0
                                    ? grade >= 3
                                      ? "2px solid #ff4d4f"
                                      : "2px solid #722ed1"
                                    : "1px solid #d9d9d9",
                                borderRadius: 8,
                                padding: 6,
                                cursor: "pointer",
                                textAlign: "center",
                                backgroundColor: isSelected
                                  ? "#e6f7ff"
                                  : f.totalScore > 0
                                    ? "#f9f0ff"
                                    : "#ffffff",
                                height: 135,
                                display: "flex",
                                flexDirection: "column",
                                justifyContent: "space-between",
                                alignItems: "center",
                              }}
                            >
                              <div
                                style={{
                                  height: 50,
                                  width: "100%",
                                  display: "flex",
                                  alignItems: "center",
                                  justifyContent: "center",
                                  background: "#f8f9fa",
                                  borderRadius: 6,
                                  padding: 2,
                                }}
                              >
                                <img
                                  src={fingerAnatomicalImg}
                                  alt={f.name}
                                  style={{
                                    maxWidth: "100%",
                                    maxHeight: "100%",
                                    objectFit: "contain",
                                  }}
                                />
                              </div>
                              <Text
                                strong
                                style={{
                                  fontSize: 11,
                                  width: "100%",
                                  textAlign: "center",
                                  display: "block",
                                  color: isSelected ? "#1677ff" : "#333",
                                  whiteSpace: "nowrap",
                                }}
                              >
                                {f.name}
                              </Text>
                              <Badge
                                count={`Grade ${grade} (${f.totalScore}/8)`}
                                style={{
                                  backgroundColor: isSelected
                                    ? "#1677ff"
                                    : f.totalScore > 0
                                      ? grade >= 3
                                        ? "#ff4d4f"
                                        : "#722ed1"
                                      : "#bfbfbf",
                                  fontSize: 10,
                                }}
                              />
                            </div>
                          </Col>
                        );
                      })}
                    </Row>

                    <Title
                      level={5}
                      style={{ marginBottom: 12, color: "#1677ff" }}
                    >
                      Right Hand Nails
                    </Title>
                    <Row gutter={[8, 8]}>
                      {fingersData.slice(5, 10).map((f, idx) => {
                        const actualIdx = idx + 5;
                        const isSelected = selectedFingerIdx === actualIdx;
                        const fingerAnatomicalImg =
                          getFingerAnatomicalImage(actualIdx);
                        const s = f.totalScore;
                        let grade = 0;
                        if (s >= 7) grade = 4;
                        else if (s >= 5) grade = 3;
                        else if (s >= 3) grade = 2;
                        else if (s >= 1) grade = 1;

                        return (
                          <Col
                            span={4}
                            key={actualIdx}
                            className="napsi-finger-col"
                            style={{ flex: "1 0 19%", minWidth: 95 }}
                          >
                            <div
                              className={`interactive-hover-card ${isSelected ? "finger-card-active" : ""}`}
                              onClick={() => setSelectedFingerIdx(actualIdx)}
                              style={{
                                border: isSelected
                                  ? "2px solid #1677ff"
                                  : f.totalScore > 0
                                    ? grade >= 3
                                      ? "2px solid #ff4d4f"
                                      : "2px solid #722ed1"
                                    : "1px solid #d9d9d9",
                                borderRadius: 8,
                                padding: 6,
                                cursor: "pointer",
                                textAlign: "center",
                                backgroundColor: isSelected
                                  ? "#e6f7ff"
                                  : f.totalScore > 0
                                    ? "#f9f0ff"
                                    : "#ffffff",
                                height: 135,
                                display: "flex",
                                flexDirection: "column",
                                justifyContent: "space-between",
                                alignItems: "center",
                              }}
                            >
                              <div
                                style={{
                                  height: 50,
                                  width: "100%",
                                  display: "flex",
                                  alignItems: "center",
                                  justifyContent: "center",
                                  background: "#f8f9fa",
                                  borderRadius: 6,
                                  padding: 2,
                                }}
                              >
                                <img
                                  src={fingerAnatomicalImg}
                                  alt={f.name}
                                  style={{
                                    maxWidth: "100%",
                                    maxHeight: "100%",
                                    objectFit: "contain",
                                  }}
                                />
                              </div>
                              <Text
                                strong
                                style={{
                                  fontSize: 11,
                                  width: "100%",
                                  textAlign: "center",
                                  display: "block",
                                  color: isSelected ? "#1677ff" : "#333",
                                  whiteSpace: "nowrap",
                                }}
                              >
                                {f.name}
                              </Text>
                              <Badge
                                count={`Grade ${grade} (${f.totalScore}/8)`}
                                style={{
                                  backgroundColor: isSelected
                                    ? "#1677ff"
                                    : f.totalScore > 0
                                      ? grade >= 3
                                        ? "#ff4d4f"
                                        : "#722ed1"
                                      : "#bfbfbf",
                                  fontSize: 10,
                                }}
                              />
                            </div>
                          </Col>
                        );
                      })}
                    </Row>
                  </Card>
                </Col>

                {/* Right Column: 4-Part Quadrant Evaluator & Database Severity Assets */}
                <Col xs={24} lg={13}>
                  {(() => {
                    const activeScore = currentFinger.totalScore;
                    let currentGrade = 0;
                    if (activeScore >= 7) currentGrade = 4;
                    else if (activeScore >= 5) currentGrade = 3;
                    else if (activeScore >= 3) currentGrade = 2;
                    else if (activeScore >= 1) currentGrade = 1;

                    return (
                      <Card
                        type="inner"
                        title={
                          <div
                            style={{
                              display: "flex",
                              justifyContent: "space-between",
                              alignItems: "center",
                            }}
                          >
                            <span>
                              Active Nail:{" "}
                              <strong style={{ color: "#1677ff" }}>
                                {currentFinger.name} ({currentFinger.hand} Hand)
                              </strong>
                            </span>
                            <Tag
                              color={
                                currentGrade >= 3
                                  ? "red"
                                  : currentGrade === 2
                                    ? "orange"
                                    : currentGrade === 1
                                      ? "purple"
                                      : "default"
                              }
                              style={{ fontSize: 14, padding: "2px 10px" }}
                            >
                              Grade {currentGrade} ({currentFinger.totalScore} /
                              8 Points)
                            </Tag>
                          </div>
                        }
                      >
                        <div
                          style={{
                            background: "#ffffff",
                            border: "1px solid #e8e8e8",
                            borderRadius: 8,
                            padding: 16,
                          }}
                        >
                          {/* Database Severity Asset Images */}
                          <div style={{ marginBottom: 16 }}>
                            <Text
                              strong
                              style={{
                                fontSize: 13,
                                display: "block",
                                marginBottom: 8,
                                color: "#333",
                              }}
                            >
                              Database Severity Asset Images (Click to set
                              grade):
                            </Text>
                            <Row gutter={[8, 8]}>
                              {[1, 2, 3, 4].map((g) => {
                                const imgObj = nailImages.find(
                                  (i) => i.score === g,
                                );
                                const fallbackUrl = `/res/assets/nail/nail${g}.png`;
                                const imgUrl = getBackendImageUrl(
                                  imgObj?.imageUrl || fallbackUrl,
                                );
                                const isCurrentGrade = currentGrade === g;

                                return (
                                  <Col span={6} key={g}>
                                    <div
                                      onClick={() => {
                                        const updated = [...fingersData];
                                        const f = {
                                          ...updated[selectedFingerIdx],
                                        };
                                        if (g === 1) {
                                          f.matrix = {
                                            A: true,
                                            B: false,
                                            C: false,
                                            D: false,
                                          };
                                          f.bed = {
                                            E: true,
                                            F: false,
                                            G: false,
                                            H: false,
                                          };
                                        } else if (g === 2) {
                                          f.matrix = {
                                            A: true,
                                            B: true,
                                            C: false,
                                            D: false,
                                          };
                                          f.bed = {
                                            E: true,
                                            F: true,
                                            G: false,
                                            H: false,
                                          };
                                        } else if (g === 3) {
                                          f.matrix = {
                                            A: true,
                                            B: true,
                                            C: true,
                                            D: false,
                                          };
                                          f.bed = {
                                            E: true,
                                            F: true,
                                            G: true,
                                            H: false,
                                          };
                                        } else {
                                          f.matrix = {
                                            A: true,
                                            B: true,
                                            C: true,
                                            D: true,
                                          };
                                          f.bed = {
                                            E: true,
                                            F: true,
                                            G: true,
                                            H: true,
                                          };
                                        }
                                        f.totalScore =
                                          Object.values(f.matrix).filter(
                                            Boolean,
                                          ).length +
                                          Object.values(f.bed).filter(Boolean)
                                            .length;
                                        updated[selectedFingerIdx] = f;
                                        setFingersData(updated);
                                      }}
                                      style={{
                                        border: isCurrentGrade
                                          ? "2px solid #1677ff"
                                          : "1px solid #d9d9d9",
                                        borderRadius: 6,
                                        padding: 4,
                                        textAlign: "center",
                                        cursor: "pointer",
                                        backgroundColor: isCurrentGrade
                                          ? "#e6f7ff"
                                          : "#fff",
                                      }}
                                    >
                                      <div
                                        style={{
                                          height: 40,
                                          display: "flex",
                                          alignItems: "center",
                                          justifyContent: "center",
                                          background: "#f5f5f5",
                                          borderRadius: 4,
                                          overflow: "hidden",
                                        }}
                                      >
                                        <img
                                          src={imgUrl}
                                          alt={`Grade ${g}`}
                                          style={{
                                            maxWidth: "100%",
                                            maxHeight: "100%",
                                            objectFit: "contain",
                                          }}
                                        />
                                      </div>
                                      <Text
                                        style={{
                                          fontSize: 11,
                                          color: isCurrentGrade
                                            ? "#1677ff"
                                            : "#333",
                                          fontWeight: isCurrentGrade
                                            ? "bold"
                                            : "normal",
                                        }}
                                      >
                                        Grade {g}
                                      </Text>
                                    </div>
                                  </Col>
                                );
                              })}
                            </Row>
                          </div>

                          <Divider style={{ margin: "16px 0" }} />

                          {/* Matrix Section */}
                          <Title
                            level={5}
                            style={{ marginTop: 0, color: "#333" }}
                          >
                            Nail Matrix Quadrants (A - D)
                          </Title>
                          <div
                            className="napsi-quadrant-row"
                            style={{
                              display: "flex",
                              alignItems: "center",
                              gap: 20,
                              marginBottom: 16,
                            }}
                          >
                            <div
                              style={{
                                width: 120,
                                height: 135,
                                display: "grid",
                                gridTemplateColumns: "1fr 1fr",
                                gridTemplateRows: "1fr 1fr",
                                position: "relative",
                                overflow: "hidden",
                                borderRadius: 8,
                                flexShrink: 0,
                                boxShadow: "0 2px 6px rgba(0,0,0,0.12)",
                              }}
                            >
                              <div
                                onClick={() =>
                                  handleToggleQuadrant(
                                    selectedFingerIdx,
                                    "matrix",
                                    "A",
                                  )
                                }
                                style={{
                                  position: "relative",
                                  cursor: "pointer",
                                }}
                              >
                                <img
                                  src={getNailPartImg(
                                    1,
                                    currentFinger.matrix.A,
                                  )}
                                  alt="Matrix Part 1"
                                  style={{
                                    width: "100%",
                                    height: "100%",
                                    objectFit: "cover",
                                  }}
                                />
                                <span
                                  style={{
                                    position: "absolute",
                                    top: 4,
                                    left: 6,
                                    color: "#fff",
                                    fontWeight: "bold",
                                    fontSize: 16,
                                  }}
                                >
                                  A
                                </span>
                              </div>
                              <div
                                onClick={() =>
                                  handleToggleQuadrant(
                                    selectedFingerIdx,
                                    "matrix",
                                    "B",
                                  )
                                }
                                style={{
                                  position: "relative",
                                  cursor: "pointer",
                                }}
                              >
                                <img
                                  src={getNailPartImg(
                                    2,
                                    currentFinger.matrix.B,
                                  )}
                                  alt="Matrix Part 2"
                                  style={{
                                    width: "100%",
                                    height: "100%",
                                    objectFit: "cover",
                                  }}
                                />
                                <span
                                  style={{
                                    position: "absolute",
                                    top: 4,
                                    right: 6,
                                    color: "#fff",
                                    fontWeight: "bold",
                                    fontSize: 16,
                                  }}
                                >
                                  B
                                </span>
                              </div>
                              <div
                                onClick={() =>
                                  handleToggleQuadrant(
                                    selectedFingerIdx,
                                    "matrix",
                                    "C",
                                  )
                                }
                                style={{
                                  position: "relative",
                                  cursor: "pointer",
                                }}
                              >
                                <img
                                  src={getNailPartImg(
                                    3,
                                    currentFinger.matrix.C,
                                  )}
                                  alt="Matrix Part 3"
                                  style={{
                                    width: "100%",
                                    height: "100%",
                                    objectFit: "cover",
                                  }}
                                />
                                <span
                                  style={{
                                    position: "absolute",
                                    bottom: 4,
                                    left: 6,
                                    color: "#fff",
                                    fontWeight: "bold",
                                    fontSize: 16,
                                  }}
                                >
                                  C
                                </span>
                              </div>
                              <div
                                onClick={() =>
                                  handleToggleQuadrant(
                                    selectedFingerIdx,
                                    "matrix",
                                    "D",
                                  )
                                }
                                style={{
                                  position: "relative",
                                  cursor: "pointer",
                                }}
                              >
                                <img
                                  src={getNailPartImg(
                                    4,
                                    currentFinger.matrix.D,
                                  )}
                                  alt="Matrix Part 4"
                                  style={{
                                    width: "100%",
                                    height: "100%",
                                    objectFit: "cover",
                                  }}
                                />
                                <span
                                  style={{
                                    position: "absolute",
                                    bottom: 4,
                                    right: 6,
                                    color: "#fff",
                                    fontWeight: "bold",
                                    fontSize: 16,
                                  }}
                                >
                                  D
                                </span>
                              </div>
                            </div>

                            <div>
                              <Text strong style={{ color: "#2a231d" }}>
                                Matrix Clinical Signs:
                              </Text>
                              <Text
                                type="secondary"
                                style={{
                                  fontSize: 13,
                                  display: "block",
                                  marginTop: 4,
                                }}
                              >
                                Pitting, Leukonychia, Crumbling, Red spots in
                                the lunula.
                              </Text>
                            </div>
                          </div>

                          {/* 1. Nail Matrix Signs Toggle Buttons */}
                          <Card
                            size="small"
                            title="1. Nail Matrix Signs (Pitting, Leukonychia, Crumbling, Red Lunula)"
                            style={{ background: "#fafafa", marginBottom: 16 }}
                          >
                            <Row gutter={[8, 8]}>
                              {[
                                { key: "A", label: "Matrix A" },
                                { key: "B", label: "Matrix B" },
                                { key: "C", label: "Matrix C" },
                                { key: "D", label: "Matrix D" },
                              ].map((q) => {
                                const active = (currentFinger.matrix as any)[
                                  q.key
                                ];
                                return (
                                  <Col span={6} key={q.key}>
                                    <Button
                                      block
                                      size="small"
                                      type={active ? "primary" : "default"}
                                      danger={active}
                                      onClick={() =>
                                        handleToggleQuadrant(
                                          selectedFingerIdx,
                                          "matrix",
                                          q.key,
                                        )
                                      }
                                    >
                                      {q.key}: {active ? "✓ Met" : "None"}
                                    </Button>
                                  </Col>
                                );
                              })}
                            </Row>
                          </Card>

                          {/* Bed Section */}
                          <Title
                            level={5}
                            style={{ marginTop: 0, color: "#333" }}
                          >
                            Nail Bed Quadrants (E - H)
                          </Title>
                          <div
                            className="napsi-quadrant-row"
                            style={{
                              display: "flex",
                              alignItems: "center",
                              gap: 20,
                              marginBottom: 16,
                            }}
                          >
                            <div
                              style={{
                                width: 120,
                                height: 135,
                                display: "grid",
                                gridTemplateColumns: "1fr 1fr",
                                gridTemplateRows: "1fr 1fr",
                                position: "relative",
                                overflow: "hidden",
                                borderRadius: 8,
                                flexShrink: 0,
                                boxShadow: "0 2px 6px rgba(0,0,0,0.12)",
                              }}
                            >
                              <div
                                onClick={() =>
                                  handleToggleQuadrant(
                                    selectedFingerIdx,
                                    "bed",
                                    "E",
                                  )
                                }
                                style={{
                                  position: "relative",
                                  cursor: "pointer",
                                }}
                              >
                                <img
                                  src={getNailPartImg(1, currentFinger.bed.E)}
                                  alt="Bed Part 1"
                                  style={{
                                    width: "100%",
                                    height: "100%",
                                    objectFit: "cover",
                                  }}
                                />
                                <span
                                  style={{
                                    position: "absolute",
                                    top: 4,
                                    left: 6,
                                    color: "#fff",
                                    fontWeight: "bold",
                                    fontSize: 16,
                                  }}
                                >
                                  E
                                </span>
                              </div>
                              <div
                                onClick={() =>
                                  handleToggleQuadrant(
                                    selectedFingerIdx,
                                    "bed",
                                    "F",
                                  )
                                }
                                style={{
                                  position: "relative",
                                  cursor: "pointer",
                                }}
                              >
                                <img
                                  src={getNailPartImg(2, currentFinger.bed.F)}
                                  alt="Bed Part 2"
                                  style={{
                                    width: "100%",
                                    height: "100%",
                                    objectFit: "cover",
                                  }}
                                />
                                <span
                                  style={{
                                    position: "absolute",
                                    top: 4,
                                    right: 6,
                                    color: "#fff",
                                    fontWeight: "bold",
                                    fontSize: 16,
                                  }}
                                >
                                  F
                                </span>
                              </div>
                              <div
                                onClick={() =>
                                  handleToggleQuadrant(
                                    selectedFingerIdx,
                                    "bed",
                                    "G",
                                  )
                                }
                                style={{
                                  position: "relative",
                                  cursor: "pointer",
                                }}
                              >
                                <img
                                  src={getNailPartImg(3, currentFinger.bed.G)}
                                  alt="Bed Part 3"
                                  style={{
                                    width: "100%",
                                    height: "100%",
                                    objectFit: "cover",
                                  }}
                                />
                                <span
                                  style={{
                                    position: "absolute",
                                    bottom: 4,
                                    left: 6,
                                    color: "#fff",
                                    fontWeight: "bold",
                                    fontSize: 16,
                                  }}
                                >
                                  G
                                </span>
                              </div>
                              <div
                                onClick={() =>
                                  handleToggleQuadrant(
                                    selectedFingerIdx,
                                    "bed",
                                    "H",
                                  )
                                }
                                style={{
                                  position: "relative",
                                  cursor: "pointer",
                                }}
                              >
                                <img
                                  src={getNailPartImg(4, currentFinger.bed.H)}
                                  alt="Bed Part 4"
                                  style={{
                                    width: "100%",
                                    height: "100%",
                                    objectFit: "cover",
                                  }}
                                />
                                <span
                                  style={{
                                    position: "absolute",
                                    bottom: 4,
                                    right: 6,
                                    color: "#fff",
                                    fontWeight: "bold",
                                    fontSize: 16,
                                  }}
                                >
                                  H
                                </span>
                              </div>
                            </div>

                            <div>
                              <Text strong style={{ color: "#2a231d" }}>
                                Bed Clinical Signs:
                              </Text>
                              <Text
                                type="secondary"
                                style={{
                                  fontSize: 13,
                                  display: "block",
                                  marginTop: 4,
                                }}
                              >
                                Splinter haemorrhages, subungual hyperkeratosis,
                                Salmon patch, Onycholysis.
                              </Text>
                            </div>
                          </div>

                          {/* 2. Nail Bed Signs Toggle Buttons */}
                          <Card
                            size="small"
                            title="2. Nail Bed Signs (Onycholysis, Hyperkeratosis, Oil drop, Splinter)"
                            style={{ background: "#fafafa" }}
                          >
                            <Row gutter={[8, 8]}>
                              {[
                                { key: "E", label: "Bed E" },
                                { key: "F", label: "Bed F" },
                                { key: "G", label: "Bed G" },
                                { key: "H", label: "Bed H" },
                              ].map((q) => {
                                const active = (currentFinger.bed as any)[
                                  q.key
                                ];
                                return (
                                  <Col span={6} key={q.key}>
                                    <Button
                                      block
                                      size="small"
                                      type={active ? "primary" : "default"}
                                      danger={active}
                                      onClick={() =>
                                        handleToggleQuadrant(
                                          selectedFingerIdx,
                                          "bed",
                                          q.key,
                                        )
                                      }
                                    >
                                      {q.key}: {active ? "✓ Met" : "None"}
                                    </Button>
                                  </Col>
                                );
                              })}
                            </Row>
                          </Card>
                        </div>
                      </Card>
                    );
                  })()}
                </Col>
              </Row>

              <Divider />

              {/* Total Calculated NAPSI Banner */}
              <div
                style={{
                  textAlign: "center",
                  padding: 16,
                  background: "#f9f0ff",
                  borderRadius: 8,
                  border: "1px solid #d3ade6",
                }}
              >
                <Text type="secondary">
                  Total Calculated NAPSI Score across 10 Nails
                </Text>
                <Title level={2} style={{ margin: "4px 0", color: "#722ed1" }}>
                  {totalNapsi} / 80 Total NAPSI Points
                </Title>
              </div>
            </Card>
          </div>
        )}

        {/* ================= STEP 4: 13 AEDV COMORBIDITIES SCREENING ================= */}
        {currentStep === 3 && (
          <div key="step-panel-3" className="calc-step-container">
            <Card
              title="Step 4: AEDV 13-Category Comorbidity Screening"
              style={{ borderColor: "#e2dcd5" }}
            >
              <Alert
                message="Clinical Comorbidity Screening Guidelines (Spanish Psoriasis Group)"
                description="Systematic screening for psoriatic arthritis, cardiovascular risk factors, metabolic syndrome, and systemic comorbidities."
                type="info"
                showIcon
                style={{ marginBottom: 20 }}
              />

              {/* Sex Selection Bar */}
              <Card
                type="inner"
                style={{
                  marginBottom: 20,
                  background: "#f0f5ff",
                  borderColor: "#adc6ff",
                }}
              >
                <Row
                  align="middle"
                  justify="space-between"
                  className="sex-selection-row"
                  gutter={[12, 12]}
                >
                  <Col>
                    <Text
                      strong
                      style={{
                        fontSize: 15,
                        color: "#1677ff",
                        marginRight: 12,
                      }}
                    >
                      Patient's Biological Sex:
                    </Text>
                    <Radio.Group
                      value={patientSex}
                      onChange={(e) => setPatientSex(e.target.value)}
                      optionType="button"
                      buttonStyle="solid"
                    >
                      <Radio.Button value="Male">Male</Radio.Button>
                      <Radio.Button value="Female">Female</Radio.Button>
                    </Radio.Group>
                  </Col>
                  <Col>
                    <Tag
                      color="purple"
                      style={{ fontSize: 13, padding: "4px 12px" }}
                    >
                      Computed BMI: {bmi} (
                      {bmi >= 30
                        ? "Obesity"
                        : bmi >= 25
                          ? "Overweight"
                          : "Normal"}
                      )
                    </Tag>
                  </Col>
                </Row>
              </Card>

              <Row gutter={[20, 20]}>
                {/* 1. PSORIATIC ARTHRITIS */}
                <Col xs={24} md={12}>
                  <Card
                    size="small"
                    title={
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text strong style={{ color: "#722ed1" }}>
                          1. Psoriatic Arthritis
                        </Text>
                        <Button
                          size="small"
                          type="primary"
                          ghost
                          icon={<QuestionCircleOutlined />}
                          onClick={() => setActiveHelpModal("ARTHRITIS")}
                        >
                          HELP
                        </Button>
                      </div>
                    }
                    style={{ height: "100%" }}
                  >
                    <Space direction="vertical" style={{ width: "100%" }}>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text>Psoriatic arthritis in treatment</Text>
                        <Switch
                          checked={psaTreated}
                          onChange={setPsaTreated}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text>
                          Inflammatory pain or peripheral joint swelling
                        </Text>
                        <Switch
                          checked={psaPeripheralPain}
                          onChange={setPsaPeripheralPain}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text>Inflammatory pain in axial skeleton</Text>
                        <Switch
                          checked={psaAxialPain}
                          onChange={setPsaAxialPain}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text>
                          Enthesitis (plantar fascia / Achilles tendon)
                        </Text>
                        <Switch
                          checked={psaEnthesitis}
                          onChange={setPsaEnthesitis}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text>Dactylitis (sausage digit)</Text>
                        <Switch
                          checked={psaDactylitis}
                          onChange={setPsaDactylitis}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                    </Space>
                  </Card>
                </Col>

                {/* 2. OBESITY */}
                <Col xs={24} md={12}>
                  <Card
                    size="small"
                    title={
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text strong style={{ color: "#fa8c16" }}>
                          2. Obesity & Body Composition
                        </Text>
                        <Button
                          size="small"
                          type="primary"
                          ghost
                          icon={<QuestionCircleOutlined />}
                          onClick={() => setActiveHelpModal("OBESITY")}
                        >
                          HELP
                        </Button>
                      </div>
                    }
                    style={{ height: "100%" }}
                  >
                    <Space direction="vertical" style={{ width: "100%" }}>
                      <Row gutter={12} align="middle">
                        <Col span={12}>
                          <Text>Height (cm):</Text>
                          <InputNumber
                            min={100}
                            max={230}
                            value={heightCm}
                            onChange={(v) => setHeightCm(v || 170)}
                            style={{ width: "100%" }}
                          />
                        </Col>
                        <Col span={12}>
                          <Text>Weight (kg):</Text>
                          <InputNumber
                            min={30}
                            max={250}
                            value={weightKg}
                            onChange={(v) => setWeightKg(v || 70)}
                            style={{ width: "100%" }}
                          />
                        </Col>
                      </Row>
                      <div>
                        <Text style={{ display: "block", marginBottom: 4 }}>
                          Abdominal perimeter (cm):
                        </Text>
                        <Select
                          value={abdominalPerimeter}
                          onChange={setAbdominalPerimeter}
                          style={{ width: "100%" }}
                        >
                          <Option value="< 80">&lt; 80 cm (Low Risk)</Option>
                          <Option value="80 ≤ x < 88">
                            80 ≤ x &lt; 88 cm (Moderate)
                          </Option>
                          <Option value="88 ≤ x < 94">
                            88 ≤ x &lt; 94 cm (High)
                          </Option>
                          <Option value="≥ 102">
                            ≥ 102 cm (Critical Risk)
                          </Option>
                        </Select>
                      </div>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                          marginTop: 4,
                        }}
                      >
                        <Text>Obesity in treatment</Text>
                        <Switch
                          checked={obesityTreated}
                          onChange={setObesityTreated}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                    </Space>
                  </Card>
                </Col>

                {/* 3. BLOOD PRESSURE */}
                <Col xs={24} md={12}>
                  <Card
                    size="small"
                    title={
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text strong style={{ color: "#f5222d" }}>
                          3. Blood Pressure (Hypertension)
                        </Text>
                        <Button
                          size="small"
                          type="primary"
                          ghost
                          icon={<QuestionCircleOutlined />}
                          onClick={() => setActiveHelpModal("BLOOD_PRESSURE")}
                        >
                          HELP
                        </Button>
                      </div>
                    }
                    style={{ height: "100%" }}
                  >
                    <Space direction="vertical" style={{ width: "100%" }}>
                      <div>
                        <Text style={{ display: "block", marginBottom: 4 }}>
                          Systolic BP (PAS):
                        </Text>
                        <Select
                          value={sbpSelect}
                          onChange={setSbpSelect}
                          style={{ width: "100%" }}
                        >
                          <Option value="< 130">&lt; 130 mmHg (Normal)</Option>
                          <Option value="130 ≤ PAS < 140">
                            130 ≤ PAS &lt; 140 mmHg (Pre-HTA)
                          </Option>
                          <Option value="PAS ≥ 140">
                            PAS ≥ 140 mmHg (Hypertension)
                          </Option>
                        </Select>
                      </div>
                      <div>
                        <Text style={{ display: "block", marginBottom: 4 }}>
                          Diastolic BP (PAD):
                        </Text>
                        <Select
                          value={dbpSelect}
                          onChange={setDbpSelect}
                          style={{ width: "100%" }}
                        >
                          <Option value="< 85">&lt; 85 mmHg (Normal)</Option>
                          <Option value="85 ≤ PAD < 90">
                            85 ≤ PAD &lt; 90 mmHg (High Normal)
                          </Option>
                          <Option value="PAD ≥ 90">
                            PAD ≥ 90 mmHg (Hypertension Stage 2)
                          </Option>
                        </Select>
                      </div>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                          marginTop: 4,
                        }}
                      >
                        <Text>HTA in treatment</Text>
                        <Switch
                          checked={htaTreated}
                          onChange={setHtaTreated}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                    </Space>
                  </Card>
                </Col>

                {/* 4. DYSLIPIDEMIA */}
                <Col xs={24} md={12}>
                  <Card
                    size="small"
                    title={
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text strong style={{ color: "#fa541c" }}>
                          4. Dyslipidemia & Cardiovascular Risk
                        </Text>
                        <Button
                          size="small"
                          type="primary"
                          ghost
                          icon={<QuestionCircleOutlined />}
                          onClick={() => setActiveHelpModal("DYSLIPIDEMIA")}
                        >
                          HELP
                        </Button>
                      </div>
                    }
                    style={{ height: "100%" }}
                  >
                    <Space direction="vertical" style={{ width: "100%" }}>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text>Total cholesterol ≥ 200 mg/dL</Text>
                        <Switch
                          checked={totalCholHigh}
                          onChange={setTotalCholHigh}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text>Hypercholesterolemia in treatment</Text>
                        <Switch
                          checked={hypercholTreated}
                          onChange={setHypercholTreated}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                      <Row gutter={8}>
                        <Col span={12}>
                          <Text style={{ fontSize: 11 }}>LDL-c (mg/dL):</Text>
                          <Select
                            value={ldlSelect}
                            onChange={setLdlSelect}
                            size="small"
                            style={{ width: "100%" }}
                          >
                            <Option value="< 70">&lt; 70</Option>
                            <Option value="70 ≤ LDL-c < 100">
                              70 ≤ LDL &lt; 100
                            </Option>
                            <Option value="100 ≤ LDL-c < 160">
                              100 ≤ LDL &lt; 160
                            </Option>
                            <Option value="≥ 160">≥ 160</Option>
                          </Select>
                        </Col>
                        <Col span={12}>
                          <Text style={{ fontSize: 11 }}>HDL-c (mg/dL):</Text>
                          <Select
                            value={hdlSelect}
                            onChange={setHdlSelect}
                            size="small"
                            style={{ width: "100%" }}
                          >
                            <Option value="≤ 40">≤ 40</Option>
                            <Option value="40 < HDL-c ≤ 50">
                              40 &lt; HDL ≤ 50
                            </Option>
                            <Option value="> 50">&gt; 50</Option>
                          </Select>
                        </Col>
                      </Row>
                    </Space>
                  </Card>
                </Col>

                {/* 5. GLYCEMIA & DIABETES */}
                <Col xs={24} md={12}>
                  <Card
                    size="small"
                    title={
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text strong style={{ color: "#d4b106" }}>
                          5. Glycemia & Diabetes Mellitus
                        </Text>
                        <Button
                          size="small"
                          type="primary"
                          ghost
                          icon={<QuestionCircleOutlined />}
                          onClick={() => setActiveHelpModal("GLYCEMIA")}
                        >
                          HELP
                        </Button>
                      </div>
                    }
                    style={{ height: "100%" }}
                  >
                    <Space direction="vertical" style={{ width: "100%" }}>
                      <Row gutter={8}>
                        <Col span={12}>
                          <Text style={{ fontSize: 11 }}>HbA1c:</Text>
                          <Select
                            value={hba1cSelect}
                            onChange={setHba1cSelect}
                            size="small"
                            style={{ width: "100%" }}
                          >
                            <Option value="< 5.7%">&lt; 5.7% (Normal)</Option>
                            <Option value="5.7% ≤ HbA1c < 6.5%">
                              5.7% ≤ HbA1c &lt; 6.5%
                            </Option>
                            <Option value="≥ 6.5%">≥ 6.5% (Diabetes)</Option>
                          </Select>
                        </Col>
                        <Col span={12}>
                          <Text style={{ fontSize: 11 }}>
                            Fasting glycemia (mg/dL):
                          </Text>
                          <Select
                            value={fastingGlycemiaSelect}
                            onChange={setFastingGlycemiaSelect}
                            size="small"
                            style={{ width: "100%" }}
                          >
                            <Option value="< 100">&lt; 100</Option>
                            <Option value="100 ≤ G < 126 (≥2 cons)">
                              100 ≤ G &lt; 126
                            </Option>
                            <Option value="≥ 126">≥ 126</Option>
                          </Select>
                        </Col>
                      </Row>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text style={{ fontSize: 12 }}>
                          Diabetes mellitus in treatment
                        </Text>
                        <Switch
                          size="small"
                          checked={dmTreated}
                          onChange={setDmTreated}
                        />
                      </div>
                    </Space>
                  </Card>
                </Col>

                {/* 6. METABOLIC SYNDROME */}
                <Col xs={24} md={12}>
                  <Card
                    size="small"
                    title={
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text strong style={{ color: "#eb2f96" }}>
                          6. Metabolic Syndrome
                        </Text>
                        <Button
                          size="small"
                          type="primary"
                          ghost
                          icon={<QuestionCircleOutlined />}
                          onClick={() =>
                            setActiveHelpModal("METABOLIC_SYNDROME")
                          }
                        >
                          HELP
                        </Button>
                      </div>
                    }
                    style={{ height: "100%" }}
                  >
                    <Space direction="vertical" style={{ width: "100%" }}>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text>Metabolic syndrome under treatment</Text>
                        <Switch
                          checked={metabolicTreated}
                          onChange={setMetabolicTreated}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                      <Alert
                        message="Auto-Evaluated Criteria"
                        description="Metabolic syndrome is flagged if ≥3 criteria are met: Obesity, Blood Pressure ≥130/85, Fasting Glucose ≥100, Triglycerides ≥150, Low HDL."
                        type="info"
                        style={{ fontSize: 11 }}
                      />
                    </Space>
                  </Card>
                </Col>

                {/* 7. ALCOHOL & TOBACCO */}
                <Col xs={24} md={12}>
                  <Card
                    size="small"
                    title={
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text strong style={{ color: "#13c2c2" }}>
                          7. Alcohol & Tobacco Risk
                        </Text>
                        <Button
                          size="small"
                          type="primary"
                          ghost
                          icon={<QuestionCircleOutlined />}
                          onClick={() => setActiveHelpModal("ALCOHOL_TOBACCO")}
                        >
                          HELP
                        </Button>
                      </div>
                    }
                    style={{ height: "100%" }}
                  >
                    <Space direction="vertical" style={{ width: "100%" }}>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text>Excessive alcohol consumption (CAGE ≥ 2)</Text>
                        <Switch
                          checked={alcoholCage}
                          onChange={setAlcoholCage}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                      <div>
                        <Text style={{ display: "block", marginBottom: 4 }}>
                          Smoker type:
                        </Text>
                        <Select
                          value={smokerType}
                          onChange={setSmokerType}
                          style={{ width: "100%" }}
                        >
                          <Option value="Non-smoking">Non-smoking</Option>
                          <Option value="Smoker">Smoker</Option>
                          <Option value="Former smoker">Former smoker</Option>
                        </Select>
                      </div>
                    </Space>
                  </Card>
                </Col>

                {/* 8. ANXIETY & DEPRESSION */}
                <Col xs={24} md={12}>
                  <Card
                    size="small"
                    title={
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text strong style={{ color: "#1890ff" }}>
                          8. Anxiety / Depression (HADS Scale)
                        </Text>
                        <Button
                          size="small"
                          type="primary"
                          ghost
                          icon={<QuestionCircleOutlined />}
                          onClick={() =>
                            setActiveHelpModal("ANXIETY_DEPRESSION")
                          }
                        >
                          HELP
                        </Button>
                      </div>
                    }
                    style={{ height: "100%" }}
                  >
                    <Space direction="vertical" style={{ width: "100%" }}>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text>Anxiety / Depression in treatment</Text>
                        <Switch
                          checked={mentalTreated}
                          onChange={setMentalTreated}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text>HADS-A ≥ 8 (Anxiety Risk)</Text>
                        <Switch
                          checked={hadsAnxietyHigh}
                          onChange={setHadsAnxietyHigh}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                      <div>
                        <Text
                          style={{
                            fontSize: 11,
                            display: "block",
                            marginBottom: 2,
                          }}
                        >
                          Scale HADS-D (Depression):
                        </Text>
                        <Select
                          value={hadsDepressionSelect}
                          onChange={setHadsDepressionSelect}
                          size="small"
                          style={{ width: "100%" }}
                        >
                          <Option value="< 8">&lt; 8 (Normal)</Option>
                          <Option value="8 ≤ HADS-D < 15">
                            8 ≤ HADS-D &lt; 15 (Moderate)
                          </Option>
                          <Option value="≥ 15">≥ 15 (Severe Depression)</Option>
                        </Select>
                      </div>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                          background: suicideIdeas ? "#fff1f0" : "transparent",
                          padding: 4,
                          borderRadius: 4,
                        }}
                      >
                        <Text
                          type={suicideIdeas ? "danger" : undefined}
                          strong={suicideIdeas}
                        >
                          Suicide Ideas
                        </Text>
                        <Switch
                          checked={suicideIdeas}
                          onChange={setSuicideIdeas}
                          checkedChildren="ALERT"
                          unCheckedChildren="No"
                        />
                      </div>
                    </Space>
                  </Card>
                </Col>

                {/* 9. NEOPLASIA */}
                <Col xs={24} md={12}>
                  <Card
                    size="small"
                    title={
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text strong style={{ color: "#2f54eb" }}>
                          9. Neoplasia (Cancer Screening)
                        </Text>
                        <Button
                          size="small"
                          type="primary"
                          ghost
                          icon={<QuestionCircleOutlined />}
                          onClick={() => setActiveHelpModal("NEOPLASIA")}
                        >
                          HELP
                        </Button>
                      </div>
                    }
                    style={{ height: "100%" }}
                  >
                    <Space direction="vertical" style={{ width: "100%" }}>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text>Neoplasia in treatment</Text>
                        <Switch
                          checked={cancerTreated}
                          onChange={setCancerTreated}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text style={{ fontSize: 11 }}>
                          Clinical suspicion (weight loss, fever, night sweats)
                        </Text>
                        <Switch
                          checked={cancerSuspicion}
                          onChange={setCancerSuspicion}
                          checkedChildren="Flagged"
                          unCheckedChildren="No"
                        />
                      </div>
                    </Space>
                  </Card>
                </Col>

                {/* 10. FATTY LIVER */}
                <Col xs={24} md={12}>
                  <Card
                    size="small"
                    title={
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text strong style={{ color: "#52c41a" }}>
                          10. Non-Alcoholic Fatty Liver (NAFLD)
                        </Text>
                        <Button
                          size="small"
                          type="primary"
                          ghost
                          icon={<QuestionCircleOutlined />}
                          onClick={() => setActiveHelpModal("NAFLD")}
                        >
                          HELP
                        </Button>
                      </div>
                    }
                    style={{ height: "100%" }}
                  >
                    <Space direction="vertical" style={{ width: "100%" }}>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text>Fatty liver N-A in treatment</Text>
                        <Switch
                          checked={nafldTreated}
                          onChange={setNafldTreated}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text>Change in liver enzymes: ALT, AST, GGT</Text>
                        <Switch
                          checked={liverEnzymesChanged}
                          onChange={setLiverEnzymesChanged}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text>Abdominal echo shows steatosis</Text>
                        <Switch
                          checked={steatosisEcho}
                          onChange={setSteatosisEcho}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                    </Space>
                  </Card>
                </Col>

                {/* 11. INFLAMMATORY BOWEL DISEASE */}
                <Col xs={24} md={12}>
                  <Card
                    size="small"
                    title={
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text strong style={{ color: "#a0d911" }}>
                          11. Inflammatory Bowel Disease (IBD)
                        </Text>
                        <Button
                          size="small"
                          type="primary"
                          ghost
                          icon={<QuestionCircleOutlined />}
                          onClick={() => setActiveHelpModal("IBD")}
                        >
                          HELP
                        </Button>
                      </div>
                    }
                    style={{ height: "100%" }}
                  >
                    <Space direction="vertical" style={{ width: "100%" }}>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text>Inflammatory bowel disease in treatment</Text>
                        <Switch
                          checked={ibdTreated}
                          onChange={setIbdTreated}
                          checkedChildren="Yes"
                          unCheckedChildren="No"
                        />
                      </div>
                      <Row gutter={[4, 4]}>
                        <Col span={12}>
                          <Switch
                            size="small"
                            checked={ibdChronicDiarrhea}
                            onChange={setIbdChronicDiarrhea}
                          />{" "}
                          <Text style={{ fontSize: 11 }}>Chronic diarrhea</Text>
                        </Col>
                        <Col span={12}>
                          <Switch
                            size="small"
                            checked={ibdBloodStool}
                            onChange={setIbdBloodStool}
                          />{" "}
                          <Text style={{ fontSize: 11 }}>Blood in stool</Text>
                        </Col>
                        <Col span={12}>
                          <Switch
                            size="small"
                            checked={ibdRectalPain}
                            onChange={setIbdRectalPain}
                          />{" "}
                          <Text style={{ fontSize: 11 }}>Rectal pain</Text>
                        </Col>
                        <Col span={12}>
                          <Switch
                            size="small"
                            checked={ibdUrgency}
                            onChange={setIbdUrgency}
                          />{" "}
                          <Text style={{ fontSize: 11 }}>
                            Intestinal urgency
                          </Text>
                        </Col>
                      </Row>
                    </Space>
                  </Card>
                </Col>

                {/* 12. KIDNEY DISEASE */}
                <Col xs={24} md={12}>
                  <Card
                    size="small"
                    title={
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text strong style={{ color: "#1890ff" }}>
                          12. Kidney Disease (CKD)
                        </Text>
                        <Button
                          size="small"
                          type="primary"
                          ghost
                          icon={<QuestionCircleOutlined />}
                          onClick={() => setActiveHelpModal("CKD")}
                        >
                          HELP
                        </Button>
                      </div>
                    }
                    style={{ height: "100%" }}
                  >
                    <Space direction="vertical" style={{ width: "100%" }}>
                      <div>
                        <Text
                          style={{
                            fontSize: 11,
                            display: "block",
                            marginBottom: 2,
                          }}
                        >
                          ACR (mg/g):
                        </Text>
                        <Select
                          value={acrSelect}
                          onChange={setAcrSelect}
                          size="small"
                          style={{ width: "100%" }}
                        >
                          <Option value="< 30">&lt; 30 (Normal)</Option>
                          <Option value="30 ≤ ACR < 300">
                            30 ≤ ACR &lt; 300 (Microalbuminuria)
                          </Option>
                          <Option value="≥ 300">
                            ≥ 300 (Macroalbuminuria)
                          </Option>
                        </Select>
                      </div>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text style={{ fontSize: 12 }}>
                          GFR &lt; 60 ml/min/1.73m²
                        </Text>
                        <Switch
                          size="small"
                          checked={gfrLow}
                          onChange={setGfrLow}
                        />
                      </div>
                      <div
                        style={{
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center",
                        }}
                      >
                        <Text style={{ fontSize: 12 }}>
                          Kidney disease in treatment
                        </Text>
                        <Switch
                          size="small"
                          checked={kidneyTreated}
                          onChange={setKidneyTreated}
                        />
                      </div>
                    </Space>
                  </Card>
                </Col>
              </Row>
            </Card>
          </div>
        )}

        {/* ================= STEP 5: EVALUATION REPORT ================= */}
        {currentStep === 4 && (
          <div key="step-panel-4" className="calc-step-container">
            <Card
              title="Step 5: Official Psoriasis Evaluation Report"
              style={{ borderColor: "#e2dcd5" }}
            >
              <div
                style={{
                  background: "#ffffff",
                  border: "1px solid #e2dcd5",
                  borderRadius: 8,
                  padding: 24,
                  marginBottom: 24,
                  boxShadow: "0 4px 16px rgba(0,0,0,0.06)",
                }}
              >
                {/* Report Header Box */}
                <div
                  className="report-header-box"
                  style={{
                    borderBottom: "2px solid #1677ff",
                    paddingBottom: 16,
                    marginBottom: 20,
                    display: "flex",
                    justifyContent: "space-between",
                    alignItems: "center",
                  }}
                >
                  <div>
                    <Title level={3} style={{ margin: 0, color: "#1677ff" }}>
                      EVALUATION REPORT
                    </Title>
                    <Text type="secondary">
                      AEDV Spanish Psoriasis Group Protocol
                    </Text>
                  </div>
                  <div
                    className="report-header-patient"
                    style={{ textAlign: "right" }}
                  >
                    <Text strong style={{ display: "block" }}>
                      Patient: {patientName || "(Field left blank)"}
                      {patientMobile ? ` (${patientMobile})` : ""}
                    </Text>
                    <Text type="secondary" style={{ fontSize: 12 }}>
                      Date: {new Date().toLocaleDateString("en-GB")}
                    </Text>
                  </div>
                </div>

                {/* Action Bar with Download Button */}
                <div
                  className="report-action-bar"
                  style={{
                    display: "flex",
                    justifyContent: "flex-end",
                    marginBottom: 20,
                  }}
                >
                  <Button
                    type="primary"
                    size="large"
                    icon={<DownloadOutlined />}
                    onClick={handleDownloadPdf}
                    className="report-download-btn"
                  >
                    Download Report (PDF)
                  </Button>
                </div>

                {/* Summary Score Badges */}
                <Row
                  gutter={[8, 8]}
                  style={{ marginBottom: 24 }}
                  className="report-summary-tags"
                >
                  <Col xs={12} sm={6}>
                    <Card
                      size="small"
                      style={{
                        background: "#f0f5ff",
                        textAlign: "center",
                        borderColor: "#adc6ff",
                      }}
                    >
                      <Text type="secondary" style={{ fontSize: 11 }}>
                        TOTAL BSA
                      </Text>
                      <Title level={3} style={{ margin: 0, color: "#1677ff" }}>
                        {totalBsa}%
                      </Title>
                    </Card>
                  </Col>
                  <Col xs={12} sm={6}>
                    <Card
                      size="small"
                      style={{
                        background: "#f6ffed",
                        textAlign: "center",
                        borderColor: "#b7eb8f",
                      }}
                    >
                      <Text type="secondary" style={{ fontSize: 11 }}>
                        CURRENT PASI
                      </Text>
                      <Title level={3} style={{ margin: 0, color: "#52c41a" }}>
                        {totalPasi.toFixed(2)}
                      </Title>
                    </Card>
                  </Col>
                  <Col xs={12} sm={6}>
                    <Card
                      size="small"
                      style={{
                        background: "#fff7e6",
                        textAlign: "center",
                        borderColor: "#ffd591",
                      }}
                    >
                      <Text type="secondary" style={{ fontSize: 11 }}>
                        PASI 75 TARGET
                      </Text>
                      <Title level={3} style={{ margin: 0, color: "#fa8c16" }}>
                        {pasi75.toFixed(2)}
                      </Title>
                    </Card>
                  </Col>
                  <Col xs={12} sm={6}>
                    <Card
                      size="small"
                      style={{
                        background: "#f9f0ff",
                        textAlign: "center",
                        borderColor: "#d3ade6",
                      }}
                    >
                      <Text type="secondary" style={{ fontSize: 11 }}>
                        CURRENT NAPSI
                      </Text>
                      <Title level={3} style={{ margin: 0, color: "#722ed1" }}>
                        {totalNapsi}
                      </Title>
                    </Card>
                  </Col>
                </Row>

                {/* 1. Body Surface Area (BSA) Section */}
                <div style={{ marginBottom: 24 }}>
                  <Title
                    level={5}
                    style={{
                      color: "#1677ff",
                      borderBottom: "1px solid #e8e8e8",
                      paddingBottom: 4,
                    }}
                  >
                    1. Body Surface Area (BSA)
                  </Title>
                  <div className="calc-table-scroll">
                    <Table
                      pagination={false}
                      size="small"
                      bordered
                      dataSource={[
                        {
                          key: "bsa",
                          head: `${(bsaHead * 10).toFixed(1)}%`,
                          trunk: `${(bsaTrunk * 30).toFixed(1)}%`,
                          arms: `${(bsaArms * 20).toFixed(1)}%`,
                          legs: `${(bsaLegs * 40).toFixed(1)}%`,
                          total: `${totalBsa}%`,
                        },
                      ]}
                      columns={[
                        {
                          title: "Head, neck (10%)",
                          dataIndex: "head",
                          key: "head",
                        },
                        {
                          title: "Trunk, groins (30%)",
                          dataIndex: "trunk",
                          key: "trunk",
                        },
                        { title: "Arms (20%)", dataIndex: "arms", key: "arms" },
                        {
                          title: "Legs, buttocks (40%)",
                          dataIndex: "legs",
                          key: "legs",
                        },
                        {
                          title: "Total BSA",
                          dataIndex: "total",
                          key: "total",
                          render: (val) => (
                            <Text strong style={{ color: "#722ed1" }}>
                              {val}
                            </Text>
                          ),
                        },
                      ]}
                    />
                  </div>
                </div>

                {/* 2. Psoriasis Area and Severity Index (PASI) Section */}
                <div style={{ marginBottom: 24 }}>
                  <Title
                    level={5}
                    style={{
                      color: "#1677ff",
                      borderBottom: "1px solid #e8e8e8",
                      paddingBottom: 4,
                    }}
                  >
                    2. Psoriasis Area and Severity Index (PASI)
                  </Title>
                  <div className="calc-table-scroll">
                    <Table
                      pagination={false}
                      size="small"
                      bordered
                      dataSource={[
                        {
                          key: "erythema",
                          feature: "Erythema",
                          head: pasiHeadE,
                          trunk: pasiTrunkE,
                          arms: pasiArmsE,
                          legs: pasiLegsE,
                        },
                        {
                          key: "scaling",
                          feature: "Scaling",
                          head: pasiHeadS,
                          trunk: pasiTrunkS,
                          arms: pasiArmsS,
                          legs: pasiLegsS,
                        },
                        {
                          key: "thickness",
                          feature: "Thickness",
                          head: pasiHeadT,
                          trunk: pasiTrunkT,
                          arms: pasiArmsT,
                          legs: pasiLegsT,
                        },
                        {
                          key: "area",
                          feature: "Area Score",
                          head: pasiHeadA,
                          trunk: pasiTrunkA,
                          arms: pasiArmsA,
                          legs: pasiLegsA,
                        },
                        {
                          key: "subtotal",
                          feature: "Subtotal",
                          head: subtotalHead.toFixed(1),
                          trunk: subtotalTrunk.toFixed(1),
                          arms: subtotalArms.toFixed(1),
                          legs: subtotalLegs.toFixed(1),
                        },
                      ]}
                      columns={[
                        {
                          title: "Feature",
                          dataIndex: "feature",
                          key: "feature",
                          render: (txt) => <Text strong>{txt}</Text>,
                        },
                        { title: "Head, neck", dataIndex: "head", key: "head" },
                        {
                          title: "Trunk, groins",
                          dataIndex: "trunk",
                          key: "trunk",
                        },
                        { title: "Arms", dataIndex: "arms", key: "arms" },
                        {
                          title: "Legs, buttocks",
                          dataIndex: "legs",
                          key: "legs",
                        },
                      ]}
                    />
                  </div>
                  <Row gutter={[12, 12]} style={{ marginTop: 12 }}>
                    <Col xs={12} sm={6}>
                      <Tag
                        color="blue"
                        style={{
                          width: "100%",
                          textAlign: "center",
                          padding: 6,
                          fontSize: 13,
                        }}
                      >
                        CURRENT PASI: <strong>{totalPasi.toFixed(2)}</strong>
                      </Tag>
                    </Col>
                    <Col xs={12} sm={6}>
                      <Tag
                        color="cyan"
                        style={{
                          width: "100%",
                          textAlign: "center",
                          padding: 6,
                          fontSize: 13,
                        }}
                      >
                        PASI 50 Target: <strong>{pasi50.toFixed(2)}</strong>
                      </Tag>
                    </Col>
                    <Col xs={12} sm={6}>
                      <Tag
                        color="purple"
                        style={{
                          width: "100%",
                          textAlign: "center",
                          padding: 6,
                          fontSize: 13,
                        }}
                      >
                        PASI 75 Target: <strong>{pasi75.toFixed(2)}</strong>
                      </Tag>
                    </Col>
                    <Col xs={12} sm={6}>
                      <Tag
                        color="green"
                        style={{
                          width: "100%",
                          textAlign: "center",
                          padding: 6,
                          fontSize: 13,
                        }}
                      >
                        PASI 90 Target: <strong>{pasi90.toFixed(2)}</strong>
                      </Tag>
                    </Col>
                  </Row>
                </div>

                {/* 3. Nail Psoriasis Severity Index (NAPSI) Section */}
                <div style={{ marginBottom: 24 }}>
                  <Title
                    level={5}
                    style={{
                      color: "#1677ff",
                      borderBottom: "1px solid #e8e8e8",
                      paddingBottom: 4,
                    }}
                  >
                    3. Nail Psoriasis Severity Index (NAPSI)
                  </Title>
                  <Row gutter={[12, 12]} style={{ marginBottom: 12 }}>
                    <Col xs={24} sm={12}>
                      <Tag
                        color="purple"
                        style={{
                          width: "100%",
                          textAlign: "center",
                          padding: 6,
                          fontSize: 13,
                        }}
                      >
                        CURRENT NAPSI: <strong>{totalNapsi}</strong>
                      </Tag>
                    </Col>
                    <Col xs={24} sm={12}>
                      <Tag
                        color="geekblue"
                        style={{
                          width: "100%",
                          textAlign: "center",
                          padding: 6,
                          fontSize: 13,
                        }}
                      >
                        NAPSI 75% Target:{" "}
                        <strong>{(totalNapsi * 0.25).toFixed(1)}</strong>
                      </Tag>
                    </Col>
                  </Row>

                  <Text
                    strong
                    style={{ fontSize: 13, display: "block", marginBottom: 6 }}
                  >
                    Detailed 10-Nails Scoring:
                  </Text>
                  <div className="calc-table-scroll">
                    <Table
                      pagination={false}
                      size="small"
                      bordered
                      dataSource={[0, 1, 2, 3, 4].map((idx) => {
                        const leftF = fingersData[idx];
                        const rightF = fingersData[idx + 5];

                        const formatScore = (f: (typeof fingersData)[0]) => {
                          if (!f || f.totalScore === 0) return "0";
                          const mKeys = Object.entries(f.matrix)
                            .filter(([_, v]) => v)
                            .map(([k]) => k);
                          const bKeys = Object.entries(f.bed)
                            .filter(([_, v]) => v)
                            .map(([k]) => k);
                          const allKeys = [...mKeys, ...bKeys].join(", ");
                          return `${f.totalScore} (${allKeys})`;
                        };

                        return {
                          key: idx,
                          finger: `${idx + 1}º Finger`,
                          leftHand: formatScore(leftF),
                          rightHand: formatScore(rightF),
                        };
                      })}
                      columns={[
                        {
                          title: "Finger",
                          dataIndex: "finger",
                          key: "finger",
                          width: "20%",
                        },
                        {
                          title: "Left Hand",
                          dataIndex: "leftHand",
                          key: "leftHand",
                          width: "40%",
                        },
                        {
                          title: "Right Hand",
                          dataIndex: "rightHand",
                          key: "rightHand",
                          width: "40%",
                        },
                      ]}
                    />
                  </div>
                </div>

                {/* 4. Comorbidities Screening Entered Values */}
                <div style={{ marginBottom: 24 }}>
                  <Title
                    level={5}
                    style={{
                      color: "#1677ff",
                      borderBottom: "1px solid #e8e8e8",
                      paddingBottom: 4,
                    }}
                  >
                    4. AEDV 13-Category Comorbidities Screening Summary
                  </Title>
                  <Row gutter={[12, 12]}>
                    <Col xs={24} sm={12}>
                      <Card
                        size="small"
                        title={
                          <Text strong style={{ color: "#722ed1" }}>
                            Sex & Psoriatic Arthritis
                          </Text>
                        }
                      >
                        <Text style={{ display: "block", fontSize: 12 }}>
                          Biological Sex: <strong>{patientSex}</strong>
                        </Text>
                        <Text style={{ display: "block", fontSize: 12 }}>
                          PsA in Treatment:{" "}
                          <strong>{psaTreated ? "Yes" : "No"}</strong>
                        </Text>
                        <Text style={{ display: "block", fontSize: 12 }}>
                          Joint Swelling / Pain:{" "}
                          <strong>{psaPeripheralPain ? "Yes" : "No"}</strong>
                        </Text>
                        <Text style={{ display: "block", fontSize: 12 }}>
                          Enthesitis:{" "}
                          <strong>{psaEnthesitis ? "Yes" : "No"}</strong>
                        </Text>
                      </Card>
                    </Col>
                    <Col xs={24} sm={12}>
                      <Card
                        size="small"
                        title={
                          <Text strong style={{ color: "#fa8c16" }}>
                            Obesity & Blood Pressure
                          </Text>
                        }
                      >
                        <Text style={{ display: "block", fontSize: 12 }}>
                          BMI: <strong>{bmi} kg/m²</strong>
                        </Text>
                        <Text style={{ display: "block", fontSize: 12 }}>
                          Abdominal Perimeter:{" "}
                          <strong>{abdominalPerimeter}</strong>
                        </Text>
                        <Text style={{ display: "block", fontSize: 12 }}>
                          Systolic BP: <strong>{sbpSelect}</strong>
                        </Text>
                        <Text style={{ display: "block", fontSize: 12 }}>
                          HTA in Treatment:{" "}
                          <strong>{htaTreated ? "Yes" : "No"}</strong>
                        </Text>
                      </Card>
                    </Col>

                    <Col xs={24} sm={12}>
                      <Card
                        size="small"
                        title={
                          <Text strong style={{ color: "#fa541c" }}>
                            Dyslipidemia & Glycemia
                          </Text>
                        }
                      >
                        <Text style={{ display: "block", fontSize: 12 }}>
                          Total Chol ≥ 200:{" "}
                          <strong>{totalCholHigh ? "Yes" : "No"}</strong>
                        </Text>
                        <Text style={{ display: "block", fontSize: 12 }}>
                          LDL-c: <strong>{ldlSelect}</strong>
                        </Text>
                        <Text style={{ display: "block", fontSize: 12 }}>
                          HbA1c: <strong>{hba1cSelect}</strong>
                        </Text>
                        <Text style={{ display: "block", fontSize: 12 }}>
                          Diabetes in Treatment:{" "}
                          <strong>{dmTreated ? "Yes" : "No"}</strong>
                        </Text>
                      </Card>
                    </Col>
                    <Col xs={24} sm={12}>
                      <Card
                        size="small"
                        title={
                          <Text strong style={{ color: "#13c2c2" }}>
                            Lifestyle & Mental Health
                          </Text>
                        }
                      >
                        <Text style={{ display: "block", fontSize: 12 }}>
                          Alcohol CAGE ≥ 2:{" "}
                          <strong>{alcoholCage ? "Yes" : "No"}</strong>
                        </Text>
                        <Text style={{ display: "block", fontSize: 12 }}>
                          Smoker Type: <strong>{smokerType}</strong>
                        </Text>
                        <Text style={{ display: "block", fontSize: 12 }}>
                          HADS-A (Anxiety):{" "}
                          <strong>
                            {hadsAnxietyHigh ? "High Risk" : "Normal"}
                          </strong>
                        </Text>
                        <Text style={{ display: "block", fontSize: 12 }}>
                          HADS-D (Depression):{" "}
                          <strong>{hadsDepressionSelect}</strong>
                        </Text>
                      </Card>
                    </Col>
                  </Row>
                </div>

                {/* Specialist Referral Alerts */}
                <Title
                  level={5}
                  style={{
                    color: "#1677ff",
                    borderBottom: "1px solid #e8e8e8",
                    paddingBottom: 4,
                  }}
                >
                  5. Clinical Recommendations & Referrals
                </Title>
                <Space
                  direction="vertical"
                  style={{ width: "100%", marginBottom: 24 }}
                >
                  {(psaTreated || psaPeripheralPain || psaEnthesitis) && (
                    <Alert
                      message="Rheumatology Referral Recommended"
                      description="Psoriatic arthritis signs detected (CASPAR criteria positive)."
                      type="warning"
                      showIcon
                    />
                  )}
                  {nafldTreated && (
                    <Alert
                      message="Hepatology / Gastroenterology Referral"
                      description="Non-alcoholic fatty liver disease (NAFLD) risk identified."
                      type="info"
                      showIcon
                    />
                  )}
                  {htaTreated && (
                    <Alert
                      message="Family Doctor / Internal Medicine Referral"
                      description="Hypertension treatment and cardiovascular monitoring."
                      type="info"
                      showIcon
                    />
                  )}
                  {!psaTreated &&
                    !psaPeripheralPain &&
                    !psaEnthesitis &&
                    !nafldTreated &&
                    !htaTreated && (
                      <Alert
                        message="Routine Clinical Follow-Up"
                        description="No urgent specialist referrals flagged based on current screening values."
                        type="success"
                        showIcon
                      />
                    )}
                </Space>
              </div>
            </Card>
          </div>
        )}

        {/* Navigation Buttons */}
        <div
          className="calc-nav-buttons-container"
          style={{
            marginTop: 24,
            display: "flex",
            justifyContent: "space-between",
          }}
        >
          {currentStep > 0 && currentStep < 4 && (
            <Button
              icon={<LeftOutlined />}
              onClick={() => setCurrentStep(currentStep - 1)}
            >
              Previous Step
            </Button>
          )}
          {currentStep < 3 && (
            <Button
              type="primary"
              icon={<RightOutlined />}
              onClick={() => setCurrentStep(currentStep + 1)}
              style={{ marginLeft: "auto" }}
            >
              Next Step
            </Button>
          )}
          {currentStep === 3 && (
            <Button
              type="primary"
              size="large"
              icon={<CheckCircleOutlined />}
              loading={submitting}
              onClick={handleCalculateAndSave}
              style={{
                marginLeft: "auto",
                backgroundColor: "#52c41a",
                borderColor: "#52c41a",
              }}
            >
              Calculate Scores & Generate Report
            </Button>
          )}
        </div>
      </Form>

      {/* AWESOME STICKY LIVE ASSESSMENT FOOTER BAR */}
      <div
        className="calc-footer-bar"
        style={{
          position: "fixed",
          bottom: 0,
          left: 0,
          right: 0,
          zIndex: 1000,
          background: "rgba(255, 255, 255, 0.96)",
          backdropFilter: "blur(10px)",
          borderTop: "2px solid #1677ff",
          boxShadow: "0 -4px 20px rgba(0, 0, 0, 0.1)",
          padding: "12px 24px",
        }}
      >
        <div
          className="calc-footer-bar-content"
          style={{
            maxWidth: 1200,
            margin: "0 auto",
            display: "flex",
            alignItems: "center",
            justifyContent: "space-between",
            flexWrap: "wrap",
            gap: 12,
          }}
        >
          <div
            className="calc-footer-tags-row"
            style={{
              display: "flex",
              alignItems: "center",
              gap: 12,
              flexWrap: "wrap",
            }}
          >
            <span
              style={{
                fontWeight: "bold",
                color: "#1677ff",
                display: "inline-flex",
                alignItems: "center",
                gap: 6,
                fontSize: 13.5,
              }}
            >
              <PieChartOutlined /> Live Score:
            </span>

            <Tag
              color={totalBsa > 10 ? "red" : "green"}
              style={{ fontSize: 12.5, padding: "3px 8px", borderRadius: 6 }}
            >
              BSA: <strong>{totalBsa}%</strong> (
              {totalBsa > 10 ? "Severe" : "Mild/Mod"})
            </Tag>

            <Tag
              color="blue"
              style={{ fontSize: 12.5, padding: "3px 8px", borderRadius: 6 }}
            >
              PASI: <strong>{totalPasi.toFixed(2)}</strong> (75%:{" "}
              {pasi75.toFixed(2)})
            </Tag>

            <Tag
              color="purple"
              style={{ fontSize: 12.5, padding: "3px 8px", borderRadius: 6 }}
            >
              NAPSI: <strong>{totalNapsi}/80</strong>
            </Tag>

            <Tag
              color="orange"
              style={{ fontSize: 12.5, padding: "3px 8px", borderRadius: 6 }}
            >
              BMI: <strong>{bmi}</strong>
            </Tag>
          </div>

          <div
            className="calc-footer-action-btn"
            style={{ display: "flex", alignItems: "center", gap: 12 }}
          >
            <Button
              type="primary"
              icon={<FilePdfOutlined />}
              onClick={() => setCurrentStep(4)}
              style={{ background: "#1677ff" }}
            >
              View Evaluation Report
            </Button>
          </div>
        </div>
      </div>

      {/* HELP MODAL DIALOG FOR CLINICAL GUIDELINES */}
      <Modal
        title={
          <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
            <QuestionCircleOutlined
              style={{ color: "#1677ff", fontSize: 20 }}
            />
            <span>
              {activeHelpModal === "ARTHRITIS" &&
                "Psoriatic Arthritis (CASPAR Guidelines)"}
              {activeHelpModal === "OBESITY" &&
                "Obesity & Abdominal Perimeter Guidelines"}
              {activeHelpModal === "BLOOD_PRESSURE" &&
                "Blood Pressure & HTA Classification"}
              {activeHelpModal === "DYSLIPIDEMIA" &&
                "Dyslipidemia & Cardiovascular Risk Guidelines"}
              {activeHelpModal === "GLYCEMIA" &&
                "Glycemia & Diabetes Mellitus Guidelines"}
              {activeHelpModal === "METABOLIC_SYNDROME" &&
                "Metabolic Syndrome Guidelines"}
              {activeHelpModal === "ALCOHOL_TOBACCO" &&
                "Alcohol (CAGE) & Smoking Guidelines"}
              {activeHelpModal === "ANXIETY_DEPRESSION" &&
                "Anxiety / Depression (HADS Scale Guidance)"}
              {activeHelpModal === "NEOPLASIA" &&
                "Neoplasia Screening Guidelines"}
              {activeHelpModal === "NAFLD" &&
                "Fatty Liver (NAFLD) Screening Guidelines"}
              {activeHelpModal === "IBD" &&
                "Inflammatory Bowel Disease Guidelines"}
              {activeHelpModal === "CKD" && "Chronic Kidney Disease Guidelines"}
            </span>
          </div>
        }
        open={!!activeHelpModal}
        onCancel={() => setActiveHelpModal(null)}
        footer={
          <Button type="primary" onClick={() => setActiveHelpModal(null)}>
            Got It
          </Button>
        }
      >
        {activeHelpModal === "ARTHRITIS" && (
          <div>
            <Paragraph>
              <strong>CASPAR Criteria for Psoriatic Arthritis:</strong>{" "}
              Inflammatory articular disease (joint, spine, or entheseal) with
              ≥3 points from:
            </Paragraph>
            <ul>
              <li>
                Current psoriasis (2 pts) or personal/family history (1 pt)
              </li>
              <li>Psoriatic nail dystrophy (1 pt)</li>
              <li>Negative Rheumatoid Factor (1 pt)</li>
              <li>Current dactylitis (1 pt) or history of dactylitis (1 pt)</li>
              <li>
                Radiographic evidence of juxta-articular new bone formation (1
                pt)
              </li>
            </ul>
          </div>
        )}
        {activeHelpModal === "OBESITY" && (
          <div>
            <Paragraph>
              <strong>
                Abdominal Perimeter Risk Cutoffs (AEDV Guidelines):
              </strong>
            </Paragraph>
            <ul>
              <li>High Risk: ≥ 102 cm (Male) / ≥ 88 cm (Female)</li>
              <li>Moderate Risk: 94-101 cm (Male) / 80-87 cm (Female)</li>
              <li>Normal: &lt; 94 cm (Male) / &lt; 80 cm (Female)</li>
            </ul>
          </div>
        )}
        {activeHelpModal === "BLOOD_PRESSURE" && (
          <div>
            <Paragraph>
              <strong>Hypertension Classification (AHA / AEDV):</strong>
            </Paragraph>
            <ul>
              <li>Normal: PAS &lt; 130 mmHg and PAD &lt; 85 mmHg</li>
              <li>High Normal / Pre-HTA: 130-139 mmHg PAS or 85-89 mmHg PAD</li>
              <li>Hypertension: PAS ≥ 140 mmHg or PAD ≥ 90 mmHg</li>
            </ul>
          </div>
        )}
        {activeHelpModal === "DYSLIPIDEMIA" && (
          <div>
            <Paragraph>
              Target LDL-c levels depend on overall cardiovascular risk category
              according to ESC/AEDV guidelines.
            </Paragraph>
          </div>
        )}
        {activeHelpModal === "GLYCEMIA" && (
          <div>
            <Paragraph>
              Fasting glycemia ≥ 126 mg/dL or HbA1c ≥ 6.5% confirms diabetes
              mellitus diagnosis on ≥2 consecutive tests.
            </Paragraph>
          </div>
        )}
        {activeHelpModal === "METABOLIC_SYNDROME" && (
          <div>
            <Paragraph>
              Metabolic syndrome diagnosis requires at least 3 of the 5
              criteria: abdominal obesity, elevated blood pressure, elevated
              fasting glucose, high triglycerides, low HDL.
            </Paragraph>
          </div>
        )}
        {activeHelpModal === "ALCOHOL_TOBACCO" && (
          <div>
            <Paragraph>
              CAGE questionnaire score ≥ 2 indicates alcohol dependence risk
              requiring clinical intervention.
            </Paragraph>
          </div>
        )}
        {activeHelpModal === "ANXIETY_DEPRESSION" && (
          <div>
            <Paragraph>
              HADS-A / HADS-D scale: 0-7 Normal, 8-10 Borderline / Doubtful, ≥
              11 Definite clinical anxiety/depression.
            </Paragraph>
          </div>
        )}
        {activeHelpModal === "NEOPLASIA" && (
          <div>
            <Paragraph>
              Screening includes excluding non-melanoma skin cancer and
              B-symptoms (unexplained fever, night sweats, weight loss).
            </Paragraph>
          </div>
        )}
        {activeHelpModal === "NAFLD" && (
          <div>
            <Paragraph>
              Non-alcoholic fatty liver disease screening via liver
              transaminases (ALT, AST, GGT) and abdominal ultrasound.
            </Paragraph>
          </div>
        )}
        {activeHelpModal === "IBD" && (
          <div>
            <Paragraph>
              Screening for Crohn's disease and Ulcerative Colitis (chronic
              diarrhea &gt;4 weeks, blood in stool, tenesmus).
            </Paragraph>
          </div>
        )}
        {activeHelpModal === "CKD" && (
          <div>
            <Paragraph>
              Albumin-to-creatinine ratio (ACR) ≥ 30 mg/g or eGFR &lt; 60
              ml/min/1.73m² indicates chronic kidney disease stage 3+.
            </Paragraph>
          </div>
        )}
      </Modal>
    </div>
  );
}
