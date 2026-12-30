-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_muzzle__ring_aura.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46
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
			r14 = (r5 * r5)
			r15 = (r2 * r2)
			r16 = fma(r6, r6, r13)
			r13 = fma(r8, r8, r14)
			r14 = fma(r7, r7, r15)
			r15 = A.RandomAttr[1]
			r17 = fma(r9, r9, r16)
			r16 = fma(r11, r11, r13)
			r13 = sqrt(r17)
			r18 = fma(r10, r10, r14)
			r14 = sqrt(r16)
			r19 = sqrt(r18)
			r20 = (r13 > 0.0)
			r21 = (r14 > 0.0)
			r22 = (r19 > 0.0)
			r23 = mn(0.0, r15)
			r24 = r17
			r25 = r14
			r14 = r13
			r13 = r19
			if r20 then
				r19 = rsq(r17)
				r24 = r19
			end
			if r21 then
				r19 = rsq(r16)
				r16 = r19
			else
				r16 = 0
			end
			r19 = r16
			if (not r20) then
				r25 = 0
			end
			K[13] = r25
			if r22 then
				r25 = rsq(r18)
				r14 = r25
			end
			if (not r20) then
				r13 = 0
			end
			r25 = (r23 + (-0.0))
			r23 = clamp(r25, 0.0, 1.0)
			K[11] = r13
			if (not r21) then
				r19 = 0
			end
			K[14] = r19
			r13 = (r23 + r12)
			if r20 then
				r23 = (r24 * r4)
				K[11] = r23
			end
			if r20 then
				r23 = (r24 * r6)
				K[13] = r23
			end
			if r21 then
				r23 = (r19 * r5)
				r12 = r23
			else
				r12 = 0
			end
			K[15] = r12
			if r21 then
				r12 = (r19 * r8)
				K[24] = r12
			else
				K[24] = 0
			end
			if r20 then
				r20 = (r24 * r9)
				K[22] = r20
			else
				K[22] = 0
			end
			if r22 then
				r20 = (r14 * r2)
				K[26] = r20
			else
				K[26] = 0
			end
			if r22 then
				r20 = (r14 * r7)
				K[18] = r20
			else
				K[18] = 0
			end
			if r22 then
				r22 = (r14 * r10)
				K[30] = r22
			else
				K[30] = 0
			end
			if r21 then
				r22 = (r19 * r11)
				K[14] = r22
			end
			if (not r21) then
				K[15] = 0
			end
			r21 = (1.0 / r3)
			r3 = (r1 * r21)
			r21 = A.RandomAttr[2]
			r22 = A.RandomAttr[3]
			r19 = (r3 + (-0.079999998211860657))
			r14 = (r3 >= 0)
			r20 = (r14 and 1.0 or 0.0)
			r14 = (r15 + r21)
			r24 = (r21 + r22)
			r12 = (r15 + r22)
			r23 = fma(r14, 0.5, (-0.5))
			r14 = fma(r24, 0.5, (-0.5))
			r24 = fma(r12, 0.5, (-0.5))
			r12 = (r15 * 2.0)
			r25 = floor(r12)
			r12 = fma(4.0909084628436156, r19, 1.0700000524520874)
			r18 = (r3 + 0)
			r16 = (r25 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (r25 > 0.0)
			r25 = (r16 and 1.0 or 0.0)
			r16 = (r22 * 2.0)
			r26 = floor(r16)
			r16 = (r3 + (-0.37000000476837158))
			r27 = (r21 * 2.0)
			r28 = fma(r18, 7.1250008149072714, 0.5)
			r29 = floor(r27)
			r27 = fma(r18, 7.1250008149072714, 0.5)
			r30 = fma(r18, 7.1250008149072714, 0.5)
			r18 = (r3 + (-0.18999999761581421))
			r31 = fma(0.70833312637276946, r16, 1.7400000095367432)
			r32 = fma(0.70833312637276946, r16, 1.7400000095367432)
			r33 = fma(0.70833312637276946, r16, 1.7400000095367432)
			r16 = (0.0 - r17)
			r17 = (r16 + r25)
			r25 = fma(1.2222223326011896, r18, 1.5199999809265137)
			r16 = fma(1.2222223326011896, r18, 1.5199999809265137)
			r34 = fma(1.2222223326011896, r18, 1.5199999809265137)
			r18 = (r26 < 0.0)
			r35 = (r18 and 1.0 or 0.0)
			r18 = fma(4.0909084628436156, r19, 1.0700000524520874)
			r36 = (r26 > 0.0)
			r26 = (r36 and 1.0 or 0.0)
			r36 = fma(4.0909084628436156, r19, 1.0700000524520874)
			r19 = (r3 + (-0.61000001430511475))
			r37 = (r29 < 0.0)
			r38 = (r37 and 1.0 or 0.0)
			r37 = (0.0 - r35)
			r35 = (r37 + r26)
			r37 = (r29 > 0.0)
			r29 = (r37 and 1.0 or 0.0)
			r37 = (r3 >= 0.079999998211860657)
			r26 = (r37 and 1.0 or 0.0)
			r37 = fma(r20, (-0.5), 0.5)
			r39 = (0.0 - r38)
			r38 = (r39 + r29)
			r39 = fma(r20, (-0.5), 0.5)
			r29 = fma(r20, (-0.5), 0.5)
			r40 = (r23 * 0)
			r23 = (0.0 - r26)
			r41 = fma(r20, r23, r20)
			r20 = fma(r19, 0.23076932481995577, 1.9099999666213989)
			r23 = fma(r19, 0.23076932481995577, 1.9099999666213989)
			r42 = fma(r19, 0.23076932481995577, 1.9099999666213989)
			r19 = fma(r40, 2.0, 0)
			r40 = (r3 >= 0.18999999761581421)
			r43 = (r40 and 1.0 or 0.0)
			r40 = fma(r28, r41, r39)
			r39 = fma(r27, r41, r29)
			r27 = A.InitRotateAttr[1]
			r29 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r44 = (r24 * 0)
			r24 = (r14 * 0)
			r14 = fma(r30, r41, r37)
			r37 = (0.0 - r43)
			r41 = fma(r26, r37, r26)
			r26 = (r38 * 0)
			r38 = (r3 >= 0.37000000476837158)
			r37 = (r38 and 1.0 or 0.0)
			r38 = fma(r44, 2.0, 0)
			r44 = fma(r24, 2.0, 0)
			r24 = A.ScaleAttr[2]
			r30 = fma(r12, r41, r40)
			r12 = fma(r18, r41, r39)
			r18 = (0.0 - r37)
			r39 = fma(r43, r18, r43)
			r18 = (r35 * 0)
			r35 = A.ScaleAttr[3]
			r43 = (r17 * 0)
			r17 = fma(r36, r41, r14)
			r14 = A.ScaleAttr[4]
			r41 = fma(r25, r39, r30)
			r30 = fma(r16, r39, r12)
			r12 = (r19 * r26)
			r16 = (r44 * r18)
			r25 = (r38 * r43)
			r36 = (r26 * r27)
			r26 = (r18 * r29)
			r18 = fma(r34, r39, r17)
			r39 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r34 = A.LocalPosAttr[3]
			r40 = fma(r12, (-2.0), r19)
			r19 = fma(r16, (-2.0), r44)
			r16 = fma(r25, (-2.0), r38)
			r25 = A.LocalVecAttr[1]
			r38 = A.LocalVecAttr[2]
			r44 = A.LocalVecAttr[3]
			r12 = (r1 + D[2][4])
			r45 = (r3 >= 0.61000001430511475)
			r46 = (r45 and 1.0 or 0.0)
			r45 = (r43 * r28)
			r43 = fma(r26, (-2.0), r29)
			r26 = fma(r36, (-2.0), r27)
			r36 = (r3 >= 1)
			r3 = (r36 and 1.0 or 0.0)
			r36 = (r12 * r12)
			r27 = (0.0 - r46)
			r29 = fma(r37, r27, r37)
			r27 = fma(r45, (-2.0), r28)
			r45 = (0.0 - r3)
			r28 = fma(r46, r45, r46)
			r46 = (r36 * 0)
			r36 = fma(r31, r29, r41)
			r31 = fma(r32, r29, r30)
			r32 = fma(r33, r29, r18)
			r33 = (r15 + (-0.5))
			r15 = (r22 + (-0.5))
			r22 = (r46 * 0.5)
			r18 = (r22 * (-1))
			r22 = (r46 * 0.5)
			r29 = (r22 * 0)
			r22 = (r21 + (-0.5))
			r21 = (r46 * 0.5)
			r46 = (r21 * 0)
			r21 = fma(r23, r28, r31)
			r31 = fma(r33, 0, r26)
			r26 = fma(r15, 0, r27)
			r15 = fma(r22, 0, r43)
			r43 = A.EmtMat0Attr[4]
			r22 = fma(r12, r25, r46)
			r25 = fma(r20, r28, r36)
			r36 = fma(r3, 2, r21)
			r21 = fma(r12, r38, r18)
			r18 = fma(r40, r1, r31)
			r40 = fma(r16, r1, r26)
			r16 = fma(r19, r1, r15)
			r19 = fma(r12, r44, r29)
			r29 = fma(r22, r14, r39)
			r39 = fma(r42, r28, r32)
			r32 = fma(r3, 2, r25)
			r25 = (r36 * r24)
			r24 = fma(r21, r14, r17)
			r17 = fma(r19, r14, r34)
			r34 = cos(r40)
			r19 = (r29 * r9)
			r9 = sin(r40)
			r40 = sin(r16)
			r14 = fma(r3, 2, r39)
			r3 = cos(r16)
			r16 = (r13 * r32)
			r32 = cos(r18)
			K[8] = (r25 * D[3][3])
			r25 = sin(r18)
			r18 = (r29 * r4)
			r4 = (r29 * r6)
			r29 = fma(r24, r10, r19)
			r19 = (r14 * r35)
			K[27] = (r16 * D[3][2])
			r16 = fma(r24, r7, r4)
			r4 = fma(r24, r2, r18)
			r18 = A.EmtMat2Attr[4]
			K[10] = (r19 * D[3][4])
			r19 = (r40 * r32)
			K[9] = (r34 * r32)
			r24 = (r3 * r32)
			r32 = (r40 * r25)
			K[12] = (r34 * r3)
			K[29] = (0.0 - r9)
			K[19] = (r34 * r40)
			K[16] = (r34 * r25)
			r34 = (r3 * r25)
			K[23] = fma(r9, r24, r32)
			r3 = A.EmtMat1Attr[4]
			r25 = (0.0 - r19)
			K[25] = fma(r9, r34, r25)
			r25 = (0.0 - r34)
			K[7] = fma(r9, r19, r25)
			K[28] = fma(r9, r32, r24)
			r32 = fma(r17, r5, r4)
			r5 = fma(r17, r11, r29)
			K[20] = (r32 + r43)
			r43 = fma(r17, r8, r16)
			K[21] = (r5 + r18)
			K[17] = (r43 + r3)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[8] * r8)
			r8 = (K[27] * r6)
			r6 = (r5 * K[29])
			r9 = (K[10] * r7)
			r7 = (r5 * K[9])
			r10 = fma(r8, K[12], r6)
			r6 = (r5 * K[16])
			r11 = fma(r8, K[23], r7)
			r7 = fma(K[19], r9, r10)
			r10 = (0.0 * r5)
			r5 = fma(r8, K[25], r6)
			r6 = fma(K[7], r9, r11)
			r11 = (0.0 + r7)
			r7 = fma(0.0, r8, r10)
			r8 = fma(K[28], r9, r5)
			r5 = (0.0 + r6)
			r6 = (r11 * K[11])
			r10 = fma(0.0, r9, r7)
			r9 = (0.0 + r8)
			r8 = (r11 * K[13])
			r7 = (r11 * K[22])
			r11 = fma(r5, K[26], r6)
			r6 = (r10 + 1.0)
			r10 = fma(r5, K[18], r8)
			r8 = fma(r5, K[30], r7)
			r7 = fma(r9, K[15], r11)
			r11 = fma(r9, K[24], r10)
			r10 = fma(r9, K[14], r8)
			r8 = fma(K[20], r6, r7)
			r7 = fma(K[17], r6, r11)
			r11 = fma(K[21], r6, r10)
			r10 = (r8 * W[0][1])
			r6 = (r8 * W[1][1])
			r9 = (r8 * W[2][1])
			r5 = (r8 * W[3][1])
			r12 = fma(r7, W[0][2], r10)
			r10 = fma(r7, W[1][2], r6)
			r6 = fma(r7, W[2][2], r9)
			r9 = fma(r11, W[0][3], r12)
			r12 = fma(r11, W[1][3], r10)
			r10 = fma(r11, W[2][3], r6)
			r6 = fma(r7, W[3][2], r5)
			r5 = (r9 + W[0][4])
			r9 = (r12 + W[1][4])
			r12 = (r10 + W[2][4])
			r10 = fma(r11, W[3][3], r6)
			r6 = (r8 * W[9][1])
			r13 = (r5 * W[7][1])
			r14 = (r12 + 0.20000000298023224)
			r12 = (r5 * W[6][1])
			r5 = (r10 + W[3][4])
			r10 = fma(r9, W[7][2], r13)
			r13 = fma(r7, W[9][2], r6)
			r6 = (r8 * W[11][1])
			r15 = (r8 * W[8][1])
			r8 = fma(r14, W[7][3], r10)
			r10 = fma(r9, W[6][2], r12)
			r9 = fma(r11, W[9][3], r13)
			r13 = fma(r7, W[11][2], r6)
			r6 = fma(r7, W[8][2], r15)
			r15 = fma(r5, W[7][4], r8)
			r8 = fma(r14, W[6][3], r10)
			r10 = (1.0 / r15)
			r15 = fma(r11, W[8][3], r6)
			r6 = fma(r5, W[6][4], r8)
			r8 = (r9 + W[9][4])
			r9 = fma(r11, W[11][3], r13)
			r11 = (r15 + W[8][4])
			r15 = (r6 * r10)
			r10 = (r9 + W[11][4])
			r9 = (r15 * r10)
			r3 = r11
			r2 = r8
			r1 = r9
			r4 = r10
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

