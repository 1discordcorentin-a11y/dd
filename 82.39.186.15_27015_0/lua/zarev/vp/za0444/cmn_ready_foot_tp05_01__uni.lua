-- oink.industries
-- lua source: lua/zarev/vp/za0444/cmn_ready_foot_tp05_01__uni.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51, r52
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
		r4 = i2f(K[4])
		if (not K[6]) then
		else
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[2]
			r7 = A.EmtMat1Attr[3]
			r8 = A.EmtMat2Attr[2]
			r9 = A.EmtMat2Attr[3]
			r10 = (r2 * r2)
			r11 = A.RandomAttr[1]
			r12 = (r5 * r5)
			r13 = A.ScaleAttr[1]
			r14 = fma(r6, r6, r10)
			r10 = fma(r7, r7, r12)
			r12 = fma(r8, r8, r14)
			r14 = sqrt(r12)
			r15 = fma(r9, r9, r10)
			r10 = sqrt(r15)
			r16 = mn(0.0, r11)
			r17 = (r16 + (-0.0))
			r16 = clamp(r17, 0.0, 1.0)
			r17 = (r14 > 0.0)
			r14 = (r10 > 0.0)
			r10 = (r16 + r13)
			if r17 then
				r16 = rsq(r12)
				r12 = r16
			else
				r12 = 0
			end
			r16 = r12
			if r14 then
				r12 = rsq(r15)
				r4 = r12
			end
			if (not r17) then
				r16 = 0
			end
			r12 = r16
			if r17 then
				r15 = (r16 * r8)
				r13 = r15
			else
				r13 = 0
			end
			r15 = r13
			if r17 then
				r18 = (r16 * r6)
				r19 = r18
			else
				r19 = 0
			end
			r18 = r19
			if r17 then
				r17 = (r16 * r2)
				r12 = r17
			end
			r17 = r12
			if r14 then
				r16 = (r4 * r9)
				r20 = r16
			else
				r20 = 0
			end
			if r14 then
				r16 = (r4 * r7)
				r21 = r16
			else
				r21 = 0
			end
			if r14 then
				r14 = (r4 * r5)
				r4 = r14
			else
				r4 = 0
			end
			r14 = (1.0 / r3)
			r3 = (r1 * r14)
			r14 = A.EmtMat2Attr[1]
			r16 = A.EmtMat1Attr[1]
			r22 = A.LocalDiffAttr[1]
			r23 = A.LocalDiffAttr[2]
			r24 = A.LocalDiffAttr[3]
			r25 = A.EmtMat0Attr[1]
			r26 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r29 = A.RandomAttr[2]
			r30 = A.RandomAttr[3]
			r31 = (r3 + (-0.77999997138977051))
			r32 = (r3 >= 0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (r22 * r14)
			r34 = (r22 * r16)
			r35 = (r22 * r25)
			r22 = fma(r33, 0, 0)
			r36 = fma(r8, r23, r32)
			r32 = fma(r6, r23, r34)
			r34 = (r25 * r26)
			r25 = (r16 * r26)
			r16 = fma(r2, r23, r35)
			r35 = (r14 * r26)
			r14 = fma(r9, r24, r36)
			r36 = fma(r7, r24, r32)
			r32 = fma(r2, r27, r34)
			r34 = fma(r6, r27, r25)
			r25 = fma(r5, r24, r16)
			r16 = fma(r8, r27, r35)
			r35 = fma(r7, r28, r34)
			r7 = fma(r9, r28, r16)
			r16 = fma(r5, r28, r32)
			r28 = (r11 + r29)
			r32 = (r29 + r30)
			r5 = (r11 + r30)
			r9 = fma(r28, 0.5, (-0.5))
			r28 = fma(r32, 0.5, (-0.5))
			r32 = fma(r5, 0.5, (-0.5))
			r5 = (r11 * 2.0)
			r34 = floor(r5)
			r5 = (r3 + (-0.079999998211860657))
			r27 = (r3 + 0)
			r8 = fma(2, r5, 0.75999999046325684)
			r24 = (r34 < 0.0)
			r6 = (r24 and 1.0 or 0.0)
			r24 = fma(2, r5, 0.75999999046325684)
			r2 = (r34 > 0.0)
			r34 = (r2 and 1.0 or 0.0)
			r2 = (r29 * 2.0)
			r26 = fma(2, r5, 0.75999999046325684)
			r5 = floor(r2)
			r2 = (r3 + (-0.50999999046325684))
			r23 = fma(9.500000093132261, r27, 0)
			r37 = fma(9.500000093132261, r27, 0)
			r38 = fma(9.500000093132261, r27, 0)
			r27 = (r3 + (-0.20000000298023224))
			r39 = fma((-0.92592599133569164), r2, 0.93999999761581421)
			r40 = fma((-0.92592599133569164), r2, 0.93999999761581421)
			r41 = fma((-0.92592599133569164), r2, 0.93999999761581421)
			r2 = (0.0 - r6)
			r6 = (r2 + r34)
			r2 = (r30 * 2.0)
			r34 = fma((-0.19354840260266576), r27, 1)
			r42 = floor(r2)
			r2 = fma((-0.19354840260266576), r27, 1)
			r43 = fma((-0.19354840260266576), r27, 1)
			r27 = fma((-3.136363217653376), r31, 0.68999999761581421)
			r44 = (r5 < 0.0)
			r45 = (r44 and 1.0 or 0.0)
			r44 = fma((-3.136363217653376), r31, 0.68999999761581421)
			r46 = (r5 > 0.0)
			r5 = (r46 and 1.0 or 0.0)
			r46 = fma((-3.136363217653376), r31, 0.68999999761581421)
			r31 = (r1 * (-0.014499555797527194))
			r1 = fma(r33, 0, 0)
			r47 = (0.0 - r45)
			r45 = (r47 + r5)
			r47 = (r9 * 0)
			r9 = (r3 >= 0.079999998211860657)
			r5 = (r9 and 1.0 or 0.0)
			r9 = fma(r33, 0, 0)
			r48 = (r42 < 0.0)
			r49 = (r48 and 1.0 or 0.0)
			r48 = (r28 * 0)
			r28 = (r42 > 0.0)
			r42 = (r28 and 1.0 or 0.0)
			r28 = (r32 * 0)
			r32 = (0.0 - r33)
			r50 = fma(r5, r32, r33)
			r32 = (0.0 - r49)
			r49 = (r32 + r42)
			r42 = exp2(r31)
			r31 = fma(r37, r50, r9)
			r37 = fma(r38, r50, r22)
			r22 = (0.0 + r36)
			r36 = A.InitRotateAttr[1]
			r38 = A.InitRotateAttr[2]
			r9 = A.InitRotateAttr[3]
			r32 = (0.0 + r14)
			r14 = (r3 >= 0.20000000298023224)
			r33 = (r14 and 1.0 or 0.0)
			r14 = (r45 * 0)
			r45 = (r49 * 0)
			r49 = (r6 * 0)
			r6 = fma(r47, 2.0, 0)
			r47 = fma(r48, 2.0, 0)
			r48 = fma(r28, 2.0, 0)
			r28 = fma(r23, r50, r1)
			r1 = (r32 + 9.99999997E-07)
			r32 = fma(r42, (-100.00009536752259), 100.00009536752259)
			r42 = (0.0 - r33)
			r50 = fma(r5, r42, r5)
			r42 = (r13 * r22)
			r5 = (r3 >= 0.50999999046325684)
			r23 = (r5 and 1.0 or 0.0)
			r5 = (r1 * r19)
			r51 = (r47 * r45)
			r52 = fma(r24, r50, r31)
			r24 = fma(r8, r50, r28)
			r8 = (0.0 - r23)
			r28 = fma(r33, r8, r33)
			r33 = (0.0 + r25)
			r25 = (r5 == r42)
			r42 = (r6 * r14)
			r5 = (r45 * r38)
			r45 = fma(r51, (-2.0), r47)
			r51 = fma(r2, r28, r52)
			r2 = (r14 * r36)
			r14 = (r3 >= 0.77999997138977051)
			r52 = (r14 and 1.0 or 0.0)
			r14 = fma(r42, (-2.0), r6)
			r42 = (r48 * r49)
			r6 = (r49 * r9)
			r49 = fma(r34, r28, r24)
			r24 = fma(r5, (-2.0), r38)
			r5 = (0.0 - r52)
			r38 = fma(r23, r5, r23)
			r23 = (r33 * r33)
			r5 = fma(r26, r50, r37)
			r26 = fma(r2, (-2.0), r36)
			r2 = (r29 + (-0.5))
			r29 = fma(r6, (-2.0), r9)
			r6 = fma(r39, r38, r49)
			r39 = fma(r22, r22, r23)
			r23 = fma(r43, r28, r5)
			r5 = fma(r40, r38, r51)
			r51 = fma(r2, 6.2831854820251465, r24)
			r2 = (r11 + (-0.5))
			r11 = (r3 >= 1)
			r3 = (r11 and 1.0 or 0.0)
			r11 = fma(r1, r1, r39)
			r39 = A.ScaleAttr[3]
			r24 = fma(r41, r38, r23)
			r38 = rsq(r11)
			r11 = (r30 + (-0.5))
			r30 = fma(r2, 1.5707963705062866, r26)
			if r25 then
				r26 = fma(r20, 0.0010000000474974513, r13)
				r15 = r26
			end
			r26 = fma(r42, (-2.0), r48)
			r42 = (0.0 - r3)
			r48 = fma(r52, r42, r52)
			if r25 then
				r52 = fma(r4, 0.0010000000474974513, r12)
				r17 = r52
			end
			r52 = A.EmtMat0Attr[4]
			r12 = fma(r11, 1.5707963705062866, r29)
			r11 = A.ScaleAttr[2]
			if r25 then
				r25 = fma(r21, 0.0010000000474974513, r19)
				r18 = r25
			end
			r25 = fma(r44, r48, r5)
			r44 = (r22 * r38)
			r22 = (r1 * r38)
			r1 = fma(r14, r32, r30)
			r14 = fma(r26, r32, r12)
			r12 = (r33 * r38)
			r33 = fma(r45, r32, r51)
			r45 = (0.0 - r15)
			r32 = (r44 * r45)
			r45 = (0.0 - r17)
			r51 = (r22 * r45)
			r45 = fma(r27, r48, r6)
			r27 = fma(r46, r48, r24)
			r46 = fma(r3, 0, r25)
			r25 = (0.0 - r18)
			r48 = (0.0 - r32)
			r32 = fma(r22, r25, r48)
			r25 = (0.0 - r15)
			r15 = (0.0 - r51)
			r51 = fma(r12, r25, r15)
			r15 = cos(r1)
			r25 = (0.0 - r18)
			r18 = (r12 * r25)
			r25 = fma(r3, 0, r45)
			r45 = cos(r33)
			r48 = (r32 * r32)
			r24 = sin(r33)
			r33 = fma(r3, 0, r27)
			r3 = sin(r1)
			K[17] = (r16 + r52)
			r52 = (r46 * r11)
			r46 = (0.0 - r17)
			r17 = (0.0 - r18)
			r18 = fma(r44, r46, r17)
			r17 = fma(r51, r51, r48)
			r48 = cos(r14)
			r46 = (r10 * r25)
			r25 = sin(r14)
			r14 = (r33 * r39)
			r39 = fma(r18, r18, r17)
			K[15] = (r46 * D[3][2])
			r46 = rsq(r39)
			K[13] = (r52 * D[3][3])
			r52 = (r45 * r3)
			r39 = (r15 * r24)
			r17 = (r3 * r24)
			r33 = (r45 * r15)
			r10 = (r15 * r48)
			r15 = (r24 * r48)
			r24 = (0.0 - r39)
			r11 = fma(r25, r52, r24)
			r24 = (0.0 - r52)
			r52 = fma(r25, r39, r24)
			r24 = fma(r25, r33, r17)
			r39 = fma(r25, r17, r33)
			r17 = (r51 * r46)
			r51 = (r10 * r44)
			r33 = (r18 * r46)
			K[21] = (r14 * D[3][4])
			r14 = (r3 * r48)
			r3 = (r45 * r48)
			r48 = (r24 * r44)
			r45 = (r32 * r46)
			r32 = (r24 * r22)
			r46 = (0.0 - r17)
			r18 = fma(r25, r46, r51)
			r46 = (r10 * r12)
			r51 = (r44 * r33)
			r16 = fma(r3, r17, r48)
			r48 = (r24 * r12)
			r24 = (r22 * r45)
			r1 = fma(r3, r33, r32)
			r32 = (0.0 - r45)
			r27 = fma(r25, r32, r46)
			r32 = (0.0 - r51)
			r51 = fma(r22, r17, r32)
			r32 = (r10 * r22)
			r10 = (r12 * r17)
			r46 = fma(r3, r45, r48)
			r3 = A.EmtMat1Attr[4]
			r48 = (r52 * r12)
			r6 = (0.0 - r24)
			r24 = fma(r12, r33, r6)
			K[8] = fma(r14, r51, r27)
			r27 = (r52 * r44)
			r12 = (0.0 - r33)
			r6 = fma(r25, r12, r32)
			r25 = A.EmtMat2Attr[4]
			r32 = (r52 * r22)
			r22 = (0.0 - r10)
			r10 = fma(r44, r45, r22)
			r44 = fma(r15, r45, r48)
			K[19] = fma(r14, r24, r18)
			K[20] = fma(r11, r51, r46)
			r46 = fma(r15, r17, r27)
			K[10] = fma(r14, r10, r6)
			K[9] = fma(r39, r51, r44)
			K[12] = fma(r11, r24, r16)
			r16 = fma(r15, r33, r32)
			K[16] = fma(r11, r10, r1)
			K[18] = fma(r39, r24, r46)
			K[14] = (r35 + r3)
			K[7] = fma(r39, r10, r16)
			K[11] = (r7 + r25)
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[13] * r5)
			r5 = (K[15] * r8)
			r8 = (K[21] * r7)
			r7 = (r6 * K[8])
			r9 = (r6 * K[19])
			r10 = fma(r5, K[20], r7)
			r7 = (r6 * K[10])
			r6 = fma(r5, K[12], r9)
			r9 = fma(r8, K[9], r10)
			r10 = fma(r5, K[16], r7)
			r7 = fma(r8, K[18], r6)
			r6 = (K[17] + r9)
			r9 = fma(r8, K[7], r10)
			r10 = (K[14] + r7)
			r7 = (0.0 + r6)
			r6 = (K[11] + r9)
			r9 = (0.0 + r10)
			r10 = (r7 * W[11][1])
			r8 = (r7 * W[10][1])
			r5 = (r7 * W[9][1])
			r11 = (r7 * W[8][1])
			r7 = (0.0 + r6)
			r6 = fma(r9, W[11][2], r10)
			r10 = fma(r9, W[10][2], r8)
			r8 = fma(r9, W[9][2], r5)
			r5 = fma(r9, W[8][2], r11)
			r9 = fma(r7, W[11][3], r6)
			r6 = fma(r7, W[10][3], r10)
			r10 = fma(r7, W[9][3], r8)
			r8 = fma(r7, W[8][3], r5)
			r5 = (r9 + W[11][4])
			r9 = (r6 + W[10][4])
			r6 = (r10 + W[9][4])
			r10 = (r8 + W[8][4])
			r2 = r10
			r3 = r6
			r1 = r9
			r4 = r5
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

