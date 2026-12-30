-- oink.industries
-- lua source: lua/zarev/vp/za0414/ew0414_bullet__smoke_end.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50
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
			r4 = A.EmtMat0Attr[3]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat1Attr[3]
			r6 = A.EmtMat1Attr[2]
			r7 = A.EmtMat2Attr[3]
			r8 = A.EmtMat2Attr[2]
			r9 = (r4 * r4)
			r10 = A.RandomAttr[1]
			r11 = (r2 * r2)
			r12 = A.ScaleAttr[1]
			r13 = fma(r5, r5, r9)
			r9 = fma(r6, r6, r11)
			r11 = fma(r7, r7, r13)
			r13 = sqrt(r11)
			r14 = fma(r8, r8, r9)
			r9 = sqrt(r14)
			r15 = mn(0.0, r10)
			r16 = (r15 + (-0.0))
			r15 = clamp(r16, 0.0, 1.0)
			r16 = (r13 > 0.0)
			r13 = (r9 > 0.0)
			r17 = (r15 + r12)
			r15 = r9
			if r16 then
				r9 = rsq(r11)
				r11 = r9
			else
				r11 = 0
			end
			r9 = r11
			if r13 then
				r11 = rsq(r14)
				r15 = r11
			end
			if (not r16) then
				r9 = 0
			end
			r11 = r9
			if r16 then
				r14 = (r9 * r7)
				r12 = r14
			else
				r12 = 0
			end
			if r16 then
				r14 = (r9 * r5)
				r18 = r14
			else
				r18 = 0
			end
			if r16 then
				r16 = (r9 * r4)
				r11 = r16
			end
			if r13 then
				r16 = (r15 * r8)
				r9 = r16
			else
				r9 = 0
			end
			r16 = r9
			if r13 then
				r14 = (r15 * r6)
				r19 = r14
			else
				r19 = 0
			end
			r14 = r19
			if r13 then
				r13 = (r15 * r2)
				r15 = r13
			else
				r15 = 0
			end
			r13 = r15
			r20 = (1.0 / r3)
			r3 = (r1 * r20)
			r20 = A.RandomAttr[3]
			r21 = A.RandomAttr[2]
			r22 = (r20 * 2.0)
			r23 = floor(r22)
			r22 = (r21 * 2.0)
			r24 = floor(r22)
			r22 = (r23 < 0.0)
			r25 = (r22 and 1.0 or 0.0)
			r22 = (r10 * 2.0)
			r26 = (r23 > 0.0)
			r23 = (r26 and 1.0 or 0.0)
			r26 = floor(r22)
			r22 = (r3 + 0)
			r27 = (0.0 - r25)
			r25 = (r27 + r23)
			r27 = fma(r22, 11.000000074505804, 0)
			r23 = fma(r22, 11.000000074505804, 0)
			r28 = fma(r22, 11.000000074505804, 0)
			r22 = (r24 < 0.0)
			r29 = (r22 and 1.0 or 0.0)
			r22 = (r24 > 0.0)
			r24 = (r22 and 1.0 or 0.0)
			r22 = (r3 + (-0.20999999344348907))
			r30 = (r3 + (-0.43000000715255737))
			r31 = (r1 * (-0.043943305035189187))
			r32 = (r26 < 0.0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (0.0 - r29)
			r29 = (r32 + r24)
			r32 = (r26 > 0.0)
			r26 = (r32 and 1.0 or 0.0)
			r32 = fma(2.5909091678778942, r22, 1.8700000047683716)
			r24 = fma(2.5909091678778942, r22, 1.8700000047683716)
			r34 = fma(2.5909091678778942, r22, 1.8700000047683716)
			r22 = fma(0.98245605229230581, r30, 2.440000057220459)
			r35 = fma(0.98245605229230581, r30, 2.440000057220459)
			r36 = fma(0.98245605229230581, r30, 2.440000057220459)
			r30 = (r21 + r20)
			r37 = (r10 + r20)
			r38 = (0.0 - r33)
			r33 = (r38 + r26)
			r38 = (r3 + (-0.10000000149011612))
			r26 = (r3 >= 0)
			r39 = (r26 and 1.0 or 0.0)
			r26 = fma(r30, 0.5, (-0.5))
			r30 = fma(r37, 0.5, (-0.5))
			r37 = exp2(r31)
			r31 = fma(7.0000003386627796, r38, 1.1000000238418579)
			r40 = fma(7.0000003386627796, r38, 1.1000000238418579)
			r41 = fma(7.0000003386627796, r38, 1.1000000238418579)
			r38 = (r3 >= 0.10000000149011612)
			r42 = (r38 and 1.0 or 0.0)
			r38 = (r10 + r21)
			r43 = fma(r39, 0, 0)
			r44 = fma(r39, 0, 0)
			r45 = fma(r39, 0, 0)
			r46 = (r26 * 0)
			r26 = (0.0 - r42)
			r47 = fma(r39, r26, r39)
			r39 = fma(r38, 0.5, (-0.5))
			r38 = (r3 >= 0.20999999344348907)
			r26 = (r38 and 1.0 or 0.0)
			r38 = fma(r37, (-33.33336512250753), 33.33336512250753)
			r37 = (r33 * 0)
			r33 = fma(r27, r47, r43)
			r27 = (r39 * 0.034906584769487381)
			r39 = fma(r28, r47, r45)
			r28 = A.InitRotateAttr[1]
			r45 = A.InitRotateAttr[2]
			r43 = A.InitRotateAttr[3]
			r48 = fma(r23, r47, r44)
			r47 = (r3 >= 0.43000000715255737)
			r23 = (r47 and 1.0 or 0.0)
			r47 = (0.0 - r26)
			r44 = fma(r42, r47, r42)
			r42 = A.ScaleAttr[2]
			r47 = fma(r27, 2.0, 0.12217304855585098)
			r27 = (r29 * 0)
			r29 = fma(r46, 2.0, 0)
			r46 = (0.0 - r23)
			r49 = fma(r26, r46, r26)
			r46 = (r25 * 0)
			r25 = fma(r40, r44, r48)
			r48 = (r30 * 0)
			r30 = fma(r31, r44, r33)
			r33 = A.EmtMat2Attr[1]
			r31 = fma(r41, r44, r39)
			r41 = A.EmtMat0Attr[1]
			r39 = (r47 * r27)
			r44 = (r29 * r46)
			r40 = fma(r24, r49, r25)
			r25 = fma(r48, 2.0, 0)
			r48 = fma(r32, r49, r30)
			r30 = A.EmtMat1Attr[1]
			r32 = fma(r34, r49, r31)
			r49 = A.ScaleAttr[4]
			r31 = fma(r39, (-2.0), r47)
			r39 = fma(r44, (-2.0), r29)
			r44 = (r1 + D[2][4])
			r29 = (r3 >= 1)
			r3 = (r29 and 1.0 or 0.0)
			r29 = A.LocalVecAttr[1]
			r47 = A.LocalVecAttr[2]
			r34 = A.LocalVecAttr[3]
			r24 = (r25 * r37)
			r26 = (r46 * r45)
			r46 = (r37 * r43)
			r37 = (r27 * r28)
			r27 = (0.0 - r3)
			r50 = fma(r23, r27, r23)
			r23 = fma(r24, (-2.0), r25)
			r24 = fma(r26, (-2.0), r45)
			r45 = fma(r46, (-2.0), r43)
			r43 = fma(r37, (-2.0), r28)
			r28 = fma(r22, r50, r48)
			r22 = fma(r35, r50, r40)
			r40 = (r10 + (-0.5))
			r10 = (r21 + (-0.5))
			r21 = (r44 * (-0.058893721300315914))
			r35 = exp2(r21)
			r21 = fma((-24.496584494012286), r35, 24.496584494012286)
			r35 = (0.0 - r21)
			r21 = (r44 + r35)
			r35 = (r21 * 24.99998658896212)
			r21 = (r35 * 0)
			r35 = (r21 * 0)
			r48 = (r21 * 0)
			r37 = (r21 * 0)
			r21 = (r44 * (-0.058893721300315914))
			r44 = exp2(r21)
			r21 = fma(r44, (-24.99998658896212), 24.99998658896212)
			r44 = (r1 < 0.0010000000474974513)
			r46 = fma(r10, 6.2831854820251465, r24)
			r10 = fma(r40, 6.2831854820251465, r43)
			r40 = fma(r21, r29, r35)
			r35 = fma(r21, r34, r37)
			r37 = fma(r21, r47, r48)
			r21 = (r1 * (-0.058893721300315914))
			r48 = exp2(r21)
			r21 = fma((-24.496584494012286), r48, 24.496584494012286)
			r48 = (0.0 - r21)
			r21 = (r1 + r48)
			r48 = (r21 * 24.99998658896212)
			r21 = (r48 * 0)
			r48 = (r21 * 0)
			r43 = (r21 * 0)
			r24 = (r21 * 0)
			r21 = (r1 * (-0.058893721300315914))
			r1 = exp2(r21)
			r21 = fma(r1, (-24.99998658896212), 24.99998658896212)
			r1 = fma(r21, r47, r43)
			r43 = (r20 + (-0.5))
			r20 = fma(r21, r34, r24)
			r24 = fma(r21, r29, r48)
			r48 = r24
			r24 = r1
			r1 = r20
			if r44 then
				r44 = (r29 * r29)
				r20 = fma(r47, r47, r44)
				r44 = fma(r34, r34, r20)
				r20 = rsq(r44)
				r44 = (r20 * r29)
				r29 = (r20 * r47)
				r47 = (r20 * r34)
				r34 = fma(r44, (-0.0010000000474974513), r40)
				r44 = fma(r29, (-0.0010000000474974513), r37)
				r29 = fma(r47, (-0.0010000000474974513), r35)
				r48 = r34
				r24 = r44
				r1 = r29
			end
			r29 = (0.0 - r48)
			r48 = (r40 + r29)
			r29 = A.LocalPosAttr[1]
			r44 = A.LocalPosAttr[2]
			r34 = A.LocalPosAttr[3]
			r47 = fma(r43, 6.2831854820251465, r45)
			r43 = fma(r39, r38, r46)
			r46 = (0.0 - r24)
			r24 = (r37 + r46)
			r46 = fma(r36, r50, r32)
			r50 = fma(r31, r38, r10)
			r10 = (r48 * r41)
			r31 = fma(r23, r38, r47)
			r47 = (r48 * r33)
			r38 = (0.0 - r1)
			r1 = (r35 + r38)
			r38 = (r48 * r30)
			r48 = fma(r3, 3, r22)
			r22 = fma(r24, r2, r10)
			r10 = fma(r3, 3, r28)
			r28 = A.ScaleAttr[3]
			r23 = fma(r24, r8, r47)
			r47 = fma(r3, 3, r46)
			r46 = fma(r24, r6, r38)
			r38 = fma(r1, r4, r22)
			r22 = cos(r50)
			r24 = (r48 * r42)
			r48 = sin(r50)
			r50 = fma(r1, r7, r23)
			r23 = fma(r1, r5, r46)
			r1 = fma(r40, r49, r29)
			r29 = cos(r31)
			r46 = (0.0 + r38)
			r38 = A.EmtMat2Attr[4]
			r42 = fma(r37, r49, r44)
			r44 = (0.0 + r23)
			r23 = (0.0 + r50)
			r50 = A.EmtMat0Attr[4]
			r3 = (r17 * r10)
			r10 = A.EmtMat1Attr[4]
			r17 = (r46 * r46)
			r36 = (r1 * r33)
			r32 = sin(r43)
			r39 = (r1 * r30)
			r45 = cos(r43)
			r43 = (r47 * r28)
			r47 = fma(r44, r44, r17)
			r17 = (r1 * r41)
			r1 = fma(r35, r49, r34)
			r34 = fma(r42, r8, r36)
			r36 = fma(r42, r6, r39)
			r39 = (r22 * r29)
			r49 = fma(r23, r23, r47)
			r47 = fma(r42, r2, r17)
			r17 = sin(r31)
			r31 = fma(r1, r7, r34)
			r34 = sqrt(r49)
			r49 = (r32 * r22)
			r42 = (r45 * r22)
			r22 = (r48 * r45)
			r28 = (r48 * r32)
			r20 = fma(r1, r5, r36)
			r36 = fma(r1, r4, r47)
			r47 = (r45 * r29)
			r45 = (r48 * r29)
			r48 = (r32 * r29)
			K[10] = (r31 + r38)
			r31 = (0.0 - r49)
			r38 = fma(r17, r22, r31)
			r31 = (0.0 - r22)
			r22 = fma(r17, r49, r31)
			r49 = (r34 < 0.0010000000474974513)
			r34 = fma(r17, r42, r28)
			r31 = fma(r17, r28, r42)
			K[12] = (r20 + r10)
			K[13] = (r36 + r50)
			r36 = r46
			r46 = r23
			r23 = r44
			if r49 then
				r49 = (r40 * r33)
				r33 = (r40 * r30)
				r30 = (r40 * r41)
				r40 = fma(r37, r8, r49)
				r49 = fma(r37, r6, r33)
				r6 = fma(r37, r2, r30)
				r2 = fma(r35, r7, r40)
				r7 = fma(r35, r5, r49)
				r49 = fma(r35, r4, r6)
				r4 = (0.0 + r2)
				r2 = (0.0 + r7)
				r7 = (0.0 + r49)
				r36 = r7
				r46 = r4
				r23 = r2
			end
			K[21] = (r3 * D[3][2])
			K[31] = (r24 * D[3][3])
			K[22] = (r43 * D[3][4])
			r43 = (0.0 - K[13])
			r24 = (r43 + W[17][1])
			r43 = (0.0 - K[12])
			r3 = (r43 + W[17][2])
			r43 = (0.0 - K[10])
			r2 = (r43 + W[17][3])
			r43 = (r24 * r24)
			r4 = fma(r3, r3, r43)
			r43 = fma(r2, r2, r4)
			r4 = rsq(r43)
			r43 = (r24 * r4)
			r24 = (r3 * r4)
			r3 = (r2 * r4)
			K[27] = (r43 * 0.10000000149011612)
			K[28] = (r24 * 0.10000000149011612)
			K[26] = (r3 * 0.10000000149011612)
			r3 = (r36 * r36)
			r24 = (r46 * r19)
			r43 = (r9 * r23)
			r2 = fma(r23, r23, r3)
			r3 = (r24 == r43)
			r24 = fma(r46, r46, r2)
			r2 = rsq(r24)
			if r3 then
				r24 = fma(r12, 0.0010000000474974513, r9)
				r16 = r24
			end
			if r3 then
				r24 = fma(r11, 0.0010000000474974513, r15)
				r13 = r24
			end
			if r3 then
				r3 = fma(r18, 0.0010000000474974513, r19)
				r14 = r3
			end
			r3 = (r2 * r23)
			r23 = (r2 * r46)
			r46 = (r2 * r36)
			r36 = (0.0 - r16)
			r2 = (r3 * r36)
			r36 = (0.0 - r13)
			r18 = (r23 * r36)
			r36 = (r34 * r3)
			r19 = (r34 * r23)
			r24 = (r39 * r23)
			r15 = (r22 * r3)
			r11 = (0.0 - r14)
			r9 = (0.0 - r2)
			r2 = fma(r23, r11, r9)
			r9 = (0.0 - r14)
			r14 = (r46 * r9)
			r9 = (0.0 - r16)
			r16 = (0.0 - r18)
			r18 = fma(r46, r9, r16)
			K[24] = (K[13] + K[27])
			K[23] = (K[12] + K[28])
			r9 = (r22 * r46)
			r16 = (r2 * r2)
			r11 = (0.0 - r13)
			r13 = (0.0 - r14)
			r14 = fma(r3, r11, r13)
			r13 = (r22 * r23)
			r22 = (0.0 - W[17][1])
			r11 = (K[24] + r22)
			r22 = (0.0 - W[17][2])
			r12 = (K[23] + r22)
			r22 = fma(r18, r18, r16)
			K[11] = (K[10] + K[26])
			r16 = (r11 * r11)
			r11 = fma(r14, r14, r22)
			r22 = rsq(r11)
			r11 = fma(r12, r12, r16)
			r16 = (0.0 - W[17][3])
			r12 = (K[11] + r16)
			r16 = (r39 * r46)
			r43 = fma(r12, r12, r11)
			r11 = sqrt(r43)
			r43 = (r2 * r22)
			r2 = (r18 * r22)
			r18 = (r14 * r22)
			r14 = (r39 * r3)
			r39 = (r34 * r46)
			r34 = (0.0 - r43)
			r22 = fma(r17, r34, r16)
			r34 = (r46 * r2)
			r16 = (0.0 - r18)
			r12 = fma(r17, r16, r24)
			r16 = (0.0 - r2)
			r24 = fma(r17, r16, r14)
			r14 = fma(r47, r43, r39)
			r39 = fma(r47, r2, r36)
			r36 = (r3 * r18)
			r16 = fma(r47, r18, r19)
			r19 = (r23 * r43)
			r47 = fma(r48, r2, r15)
			r15 = (0.0 - r34)
			r34 = fma(r3, r43, r15)
			r15 = fma(r48, r43, r9)
			r43 = (0.0 - r36)
			r36 = fma(r23, r2, r43)
			r2 = fma(r48, r18, r13)
			r13 = (0.0 - r19)
			r19 = fma(r46, r18, r13)
			K[20] = fma(r45, r36, r22)
			K[18] = fma(r38, r36, r14)
			K[19] = fma(r45, r19, r24)
			K[25] = fma(r31, r36, r15)
			K[16] = fma(r45, r34, r12)
			K[29] = fma(r38, r19, r39)
			K[17] = fma(r31, r19, r47)
			K[14] = fma(r38, r34, r16)
			K[15] = fma(r31, r34, r2)
			r31 = mn(r11, 1)
			K[9] = (r31 * 1)
			K[8] = (0.0 - K[24])
			K[7] = (0.0 - K[23])
			K[30] = (0.0 - K[11])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r6 = (K[22] * r7)
			r7 = (K[21] * r8)
			r8 = (K[31] * r5)
			r5 = (r8 * K[20])
			r9 = (r8 * K[19])
			r10 = (r8 * K[16])
			r8 = fma(r7, K[18], r5)
			r5 = fma(r7, K[29], r9)
			r9 = fma(r6, K[25], r8)
			r8 = fma(r7, K[14], r10)
			r10 = fma(r6, K[17], r5)
			r5 = (K[13] + r9)
			r9 = fma(r6, K[15], r8)
			r8 = (K[12] + r10)
			r10 = (r5 + K[27])
			r5 = (K[10] + r9)
			r9 = (r8 + K[28])
			r8 = (K[8] + r10)
			r10 = (r5 + K[26])
			r5 = (K[7] + r9)
			r9 = (0.0 + r8)
			r8 = (K[30] + r10)
			r10 = (0.0 + r5)
			r5 = fma(K[9], r9, K[24])
			r9 = (0.0 + r8)
			r8 = fma(K[9], r10, K[23])
			r10 = (r5 * W[9][1])
			r6 = (r5 * W[11][1])
			r7 = (r5 * W[10][1])
			r11 = (r5 * W[8][1])
			r5 = fma(K[9], r9, K[11])
			r9 = fma(r8, W[9][2], r10)
			r10 = fma(r8, W[11][2], r6)
			r6 = fma(r8, W[10][2], r7)
			r7 = fma(r8, W[8][2], r11)
			r8 = fma(r5, W[9][3], r9)
			r9 = fma(r5, W[11][3], r10)
			r10 = fma(r5, W[10][3], r6)
			r6 = fma(r5, W[8][3], r7)
			r7 = (r8 + W[9][4])
			r8 = (r9 + W[11][4])
			r9 = (r10 + W[10][4])
			r10 = (r6 + W[8][4])
			r2 = r10
			r4 = r7
			r1 = r9
			r3 = r8
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

