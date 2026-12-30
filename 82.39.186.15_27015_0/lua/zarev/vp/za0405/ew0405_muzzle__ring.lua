-- oink.industries
-- lua source: lua/zarev/vp/za0405/ew0405_muzzle__ring.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = A.ScaleAttr[1]
			r13 = (r4 * r4)
			r14 = (r2 * r2)
			r15 = (r5 * r5)
			r16 = fma(r6, r6, r13)
			r13 = fma(r7, r7, r14)
			r14 = A.RandomAttr[1]
			r17 = fma(r8, r8, r15)
			r15 = fma(r9, r9, r16)
			r16 = fma(r10, r10, r13)
			r13 = sqrt(r15)
			r18 = fma(r11, r11, r17)
			r17 = sqrt(r16)
			r19 = sqrt(r18)
			r20 = (r13 > 0.0)
			r21 = (r17 > 0.0)
			r17 = (r19 > 0.0)
			r22 = mn(0.0, r14)
			r23 = r15
			r24 = r13
			r13 = r19
			if r20 then
				r19 = rsq(r15)
				r23 = r19
			end
			if r21 then
				r19 = rsq(r16)
				r16 = r19
			else
				r16 = 0
			end
			r19 = r16
			if r17 then
				r16 = rsq(r18)
				r24 = r16
			end
			if (not r20) then
				r13 = 0
			end
			r16 = (r22 + (-0.0))
			r22 = clamp(r16, 0.0, 1.0)
			K[29] = r13
			if (not r21) then
				r19 = 0
			end
			K[8] = r19
			r13 = (r22 + r12)
			if r20 then
				r22 = (r23 * r4)
				K[29] = r22
			end
			if r20 then
				r22 = (r23 * r6)
				K[13] = r22
			else
				K[13] = 0
			end
			if r21 then
				r22 = (r19 * r2)
				K[26] = r22
			else
				K[26] = 0
			end
			if r21 then
				r22 = (r19 * r7)
				K[10] = r22
			else
				K[10] = 0
			end
			if r20 then
				r20 = (r23 * r9)
				K[30] = r20
			else
				K[30] = 0
			end
			if r21 then
				r21 = (r19 * r10)
				K[8] = r21
			end
			if r17 then
				r21 = (r24 * r5)
				r19 = r21
			else
				r19 = 0
			end
			K[25] = r19
			if r17 then
				r19 = (r24 * r8)
				K[16] = r19
			else
				K[16] = 0
			end
			if r17 then
				r19 = (r24 * r11)
				K[28] = r19
			else
				K[28] = 0
			end
			if (not r17) then
				K[25] = 0
			end
			r17 = (1.0 / r3)
			r3 = (r1 * r17)
			r17 = A.RandomAttr[2]
			r19 = A.RandomAttr[3]
			r24 = (r14 * 2.0)
			r21 = floor(r24)
			r24 = (r14 + r17)
			r20 = (r17 + r19)
			r23 = (r14 + r19)
			r22 = fma(r24, 0.5, (-0.5))
			r24 = fma(r20, 0.5, (-0.5))
			r20 = fma(r23, 0.5, (-0.5))
			r23 = (r21 < 0.0)
			r12 = (r23 and 1.0 or 0.0)
			r23 = (r21 > 0.0)
			r21 = (r23 and 1.0 or 0.0)
			r23 = (r3 + 0)
			r16 = (r3 + (-0.61000001430511475))
			r18 = fma(r23, 1.2, 0.090000003576278687)
			r15 = fma(r23, 1.2, 0.090000003576278687)
			r25 = fma(r23, (-0.46666620307500351), 1.1399999856948853)
			r23 = (0.0 - r12)
			r12 = (r23 + r21)
			r21 = (r3 + (-0.28999999165534973))
			r23 = (r17 * 2.0)
			r26 = floor(r23)
			r23 = (r3 + (-0.15000000596046448))
			r27 = fma(1.9999996026357174, r21, 0.72000002861022949)
			r28 = fma(1.9999996026357174, r21, 0.72000002861022949)
			r29 = fma((-1.8000001986821415), r21, 0.97000002861022949)
			r21 = (r19 * 2.0)
			r30 = (r3 + (-0.43999999761581421))
			r31 = floor(r21)
			r21 = fma(3.2142861704437564, r23, 0.27000001072883606)
			r32 = fma(3.2142861704437564, r23, 0.27000001072883606)
			r33 = fma((-0.71428595757000346), r23, 1.0700000524520874)
			r23 = (r3 + (-0.81000000238418579))
			r34 = fma(0.30000032782556579, r16, 1.1399999856948853)
			r35 = fma(0.70588231169229143, r30, 1.0199999809265137)
			r36 = fma(0.70588231169229143, r30, 1.0199999809265137)
			r37 = fma((-4.117646584461351), r30, 0.69999998807907104)
			r30 = fma(0.30000032782556579, r16, 1.1399999856948853)
			r38 = (r26 < 0.0)
			r39 = (r38 and 1.0 or 0.0)
			r38 = fma(0, r23, 1.2000000476837158)
			r40 = (r26 > 0.0)
			r26 = (r40 and 1.0 or 0.0)
			r40 = fma(0, r23, 1.2000000476837158)
			r41 = fma(0, r23, 0)
			r23 = fma(0, r16, 0)
			r16 = (r31 < 0.0)
			r42 = (r16 and 1.0 or 0.0)
			r16 = (r22 * 0)
			r22 = (r31 > 0.0)
			r31 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r39)
			r39 = (r22 + r26)
			r26 = (r3 >= 0)
			r22 = (r26 and 1.0 or 0.0)
			r26 = (r3 >= 0.15000000596046448)
			r43 = (r26 and 1.0 or 0.0)
			r26 = (r24 * 0)
			r24 = (r3 >= 0.28999999165534973)
			r44 = (r24 and 1.0 or 0.0)
			r24 = (0.0 - r42)
			r42 = (r24 + r31)
			r24 = fma(r22, (-0.090000003576278687), 0.090000003576278687)
			r31 = fma(r22, (-0.090000003576278687), 0.090000003576278687)
			r45 = fma(r22, (-1.1399999856948853), 1.1399999856948853)
			r46 = (0.0 - r43)
			r47 = fma(r22, r46, r22)
			r46 = (0.0 - r44)
			r22 = fma(r43, r46, r43)
			r46 = fma(r16, 2.0, 0)
			r16 = (r3 >= 0.43999999761581421)
			r43 = (r16 and 1.0 or 0.0)
			r16 = fma(r26, 2.0, 0)
			r26 = (r42 * 0)
			r42 = fma(r18, r47, r24)
			r24 = fma(r15, r47, r31)
			r15 = A.InitRotateAttr[1]
			r31 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			r48 = fma(r25, r47, r45)
			r45 = (r39 * 1)
			r39 = fma(r21, r22, r42)
			r21 = (0.0 - r43)
			r42 = fma(r44, r21, r44)
			r21 = (r12 * 0)
			r12 = fma(r32, r22, r24)
			r24 = fma(r33, r22, r48)
			r33 = (r20 * 0.17453292012214661)
			r20 = (r46 * r45)
			r22 = (r16 * r26)
			r48 = fma(r27, r42, r39)
			r27 = fma(r28, r42, r12)
			r12 = fma(r33, 2.0, 0.043633230030536652)
			r33 = fma(r29, r42, r24)
			r42 = fma(r20, (-2.0), r46)
			r20 = fma(r22, (-2.0), r16)
			r22 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r46 = A.LocalVecAttr[3]
			r24 = (r1 + D[2][4])
			r29 = (r3 >= 0.61000001430511475)
			r28 = (r29 and 1.0 or 0.0)
			r29 = (r12 * r21)
			r39 = (r26 * r31)
			r26 = (r21 * r18)
			r21 = (r45 * r15)
			r45 = (0.0 - r28)
			r32 = fma(r43, r45, r43)
			r43 = fma(r29, (-2.0), r12)
			r12 = (r3 >= 0.81000000238418579)
			r29 = (r12 and 1.0 or 0.0)
			r12 = fma(r39, (-2.0), r31)
			r31 = fma(r26, (-2.0), r18)
			r18 = fma(r21, (-2.0), r15)
			r15 = fma(r35, r32, r48)
			r48 = fma(r36, r32, r27)
			r27 = fma(r37, r32, r33)
			r33 = (0.0 - r29)
			r32 = fma(r28, r33, r28)
			r33 = (r24 * (-0.11247471066569367))
			r28 = exp2(r33)
			r33 = fma((-12.826839130869992), r28, 12.826839130869992)
			r28 = (0.0 - r33)
			r33 = (r24 + r28)
			r28 = (r33 * 13.333335452609928)
			r33 = (r28 * 0.0030000000260770321)
			r28 = (r33 * 0)
			r37 = (r33 * 0)
			r36 = (r33 * 1)
			r33 = (r24 * (-0.11247471066569367))
			r24 = exp2(r33)
			r33 = fma(r24, (-13.333335452609928), 13.333335452609928)
			r24 = (r3 >= 1)
			r3 = (r24 and 1.0 or 0.0)
			r24 = A.ScaleAttr[2]
			r35 = (r14 + (-0.5))
			r14 = fma(r30, r32, r48)
			r48 = (r19 + (-0.5))
			r19 = (r17 + (-0.5))
			r17 = fma(r34, r32, r15)
			r34 = A.ScaleAttr[3]
			r15 = (0.0 - r3)
			r30 = fma(r29, r15, r29)
			r15 = fma(r35, 0.52359879016876221, r18)
			r35 = fma(r23, r32, r27)
			r32 = A.ScaleAttr[4]
			r23 = fma(r48, 6.2831854820251465, r31)
			r48 = fma(r19, 0.52359879016876221, r12)
			r19 = fma(r40, r30, r14)
			r40 = fma(r38, r30, r17)
			r38 = fma(r42, r1, r15)
			r42 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r14 = fma(r41, r30, r35)
			r30 = fma(r43, r1, r23)
			r23 = fma(r20, r1, r48)
			r20 = fma(r3, 1.2000000476837158, r19)
			r19 = fma(r3, 1.2000000476837158, r40)
			r40 = fma(r33, r22, r28)
			r22 = fma(r3, 0, r14)
			r14 = fma(r33, r16, r37)
			r37 = (r20 * r24)
			r24 = cos(r30)
			r20 = (r13 * r19)
			r19 = sin(r30)
			r30 = fma(r33, r46, r36)
			r36 = cos(r23)
			r33 = (r22 * r34)
			r34 = sin(r23)
			K[19] = (r37 * D[3][3])
			r37 = cos(r38)
			K[17] = (r20 * D[3][2])
			r20 = sin(r38)
			K[20] = (r33 * D[3][4])
			r33 = fma(r14, r32, r15)
			K[24] = (r24 * r36)
			r15 = fma(r40, r32, r42)
			r42 = fma(r30, r32, r17)
			K[7] = (0.0 - r19)
			r32 = (r37 * r36)
			r30 = (r20 * r34)
			K[9] = (r24 * r37)
			r17 = (r37 * r34)
			r37 = (r15 * r6)
			r6 = (r15 * r9)
			K[11] = fma(r19, r32, r30)
			r9 = A.EmtMat2Attr[4]
			r40 = (r20 * r36)
			K[21] = (r24 * r34)
			K[12] = (r24 * r20)
			r20 = fma(r33, r10, r6)
			r6 = A.EmtMat0Attr[4]
			r10 = (r15 * r4)
			r15 = (0.0 - r40)
			K[18] = fma(r19, r17, r15)
			r15 = (0.0 - r17)
			K[23] = fma(r19, r40, r15)
			r15 = A.EmtMat1Attr[4]
			K[27] = fma(r19, r30, r32)
			r19 = fma(r33, r7, r37)
			r37 = fma(r33, r2, r10)
			r10 = fma(r42, r8, r19)
			r8 = fma(r42, r5, r37)
			K[22] = (r8 + r6)
			r6 = fma(r42, r11, r20)
			K[15] = (r10 + r15)
			K[14] = (r6 + r9)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[19] * r5)
			r5 = (K[17] * r8)
			r8 = (r6 * K[7])
			r9 = (K[20] * r7)
			r7 = fma(r5, K[24], r8)
			r8 = (r6 * K[9])
			r10 = fma(r5, K[11], r8)
			r8 = fma(K[21], r9, r7)
			r7 = (r6 * K[12])
			r11 = fma(K[18], r9, r10)
			r10 = (0.0 + r8)
			r8 = (0.0 * r6)
			r6 = fma(r5, K[23], r7)
			r7 = (0.0 + r11)
			r11 = (r10 * K[29])
			r12 = fma(0.0, r5, r8)
			r8 = fma(K[27], r9, r6)
			r6 = fma(r7, K[26], r11)
			r11 = (r10 * K[13])
			r5 = (0.0 + r8)
			r8 = fma(0.0, r9, r12)
			r9 = (r10 * K[30])
			r10 = fma(r7, K[10], r11)
			r11 = fma(r5, K[25], r6)
			r6 = (r8 + 1.0)
			r8 = fma(r7, K[8], r9)
			r9 = fma(r5, K[16], r10)
			r10 = fma(K[22], r6, r11)
			r11 = fma(r5, K[28], r8)
			r5 = fma(K[15], r6, r9)
			r9 = (r10 * W[11][1])
			r8 = (r10 * W[9][1])
			r7 = (r10 * W[8][1])
			r12 = (r10 * W[10][1])
			r10 = fma(K[14], r6, r11)
			r11 = fma(r5, W[11][2], r9)
			r9 = fma(r5, W[9][2], r8)
			r8 = fma(r5, W[8][2], r7)
			r7 = fma(r5, W[10][2], r12)
			r12 = fma(r10, W[11][3], r11)
			r11 = fma(r10, W[9][3], r9)
			r9 = fma(r10, W[8][3], r8)
			r8 = fma(r10, W[10][3], r7)
			r10 = (r12 + W[11][4])
			r12 = (r11 + W[9][4])
			r11 = (r9 + W[8][4])
			r9 = (r8 + W[10][4])
			r2 = r11
			r4 = r12
			r1 = r9
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

