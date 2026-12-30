-- oink.industries
-- lua source: lua/zarev/vp/za0442/ew0442_head__ring_wind.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43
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
			K[9] = r19
			r13 = (r22 + r12)
			if r20 then
				r22 = (r23 * r4)
				K[29] = r22
			end
			if r20 then
				r22 = (r23 * r6)
				K[16] = r22
			else
				K[16] = 0
			end
			if r21 then
				r22 = (r19 * r2)
				K[25] = r22
			else
				K[25] = 0
			end
			if r21 then
				r22 = (r19 * r7)
				K[12] = r22
			else
				K[12] = 0
			end
			if r20 then
				r20 = (r23 * r9)
				K[30] = r20
			else
				K[30] = 0
			end
			if r21 then
				r21 = (r19 * r10)
				K[9] = r21
			end
			if r17 then
				r21 = (r24 * r5)
				r19 = r21
			else
				r19 = 0
			end
			K[24] = r19
			if r17 then
				r19 = (r24 * r8)
				K[17] = r19
			else
				K[17] = 0
			end
			if r17 then
				r19 = (r24 * r11)
				K[21] = r19
			else
				K[21] = 0
			end
			if (not r17) then
				K[24] = 0
			end
			r17 = (1.0 / r3)
			r3 = (r1 * r17)
			r17 = A.RandomAttr[2]
			r19 = A.RandomAttr[3]
			r24 = (r14 + r17)
			r21 = (r17 + r19)
			r20 = (r14 + r19)
			r23 = fma(r24, 0.5, (-0.5))
			r24 = fma(r21, 0.5, (-0.5))
			r21 = fma(r20, 0.5, (-0.5))
			r20 = (r14 * 2.0)
			r22 = floor(r20)
			r20 = (r3 + 0)
			r12 = (r3 + (-0.40999999642372131))
			r16 = (r17 * 2.0)
			r18 = floor(r16)
			r16 = fma(r20, 2.3332999298974881, 0.26061001420021057)
			r15 = fma(r20, 0, 1)
			r25 = fma(r20, 2.3332999298974881, 0.26061001420021057)
			r20 = (r19 * 2.0)
			r26 = (r3 + (-0.20000000298023224))
			r27 = floor(r20)
			r20 = fma(r12, 0.31344829836441768, 0.85758000612258911)
			r28 = fma(r12, 0, 1)
			r29 = fma(r12, 0.31344829836441768, 0.85758000612258911)
			r12 = fma(0.62052382408369744, r26, 0.72727000713348389)
			r30 = (r22 < 0.0)
			r31 = (r30 and 1.0 or 0.0)
			r30 = fma(0, r26, 1)
			r32 = (r22 > 0.0)
			r22 = (r32 and 1.0 or 0.0)
			r32 = fma(0.62052382408369744, r26, 0.72727000713348389)
			r26 = (r3 + (-0.69999998807907104))
			r33 = (0.0 - r31)
			r31 = (r33 + r22)
			r22 = (r18 < 0.0)
			r33 = (r22 and 1.0 or 0.0)
			r22 = (r1 * (-0.10469736757103847))
			r34 = (r18 > 0.0)
			r18 = (r34 and 1.0 or 0.0)
			r34 = fma(r26, 0.17173329306708601, 0.94848001003265381)
			r35 = fma(r26, 0, 1)
			r36 = fma(r26, 0.17173329306708601, 0.94848001003265381)
			r26 = (r27 < 0.0)
			r37 = (r26 and 1.0 or 0.0)
			r26 = (r27 > 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = (r3 >= 0)
			r38 = (r26 and 1.0 or 0.0)
			r26 = (r3 >= 0.20000000298023224)
			r39 = (r26 and 1.0 or 0.0)
			r26 = (0.0 - r33)
			r33 = (r26 + r18)
			r26 = (0.0 - r37)
			r37 = (r26 + r27)
			r26 = fma(r38, (-0.26061001420021057), 0.26061001420021057)
			r27 = exp2(r22)
			r22 = fma(r38, (-1), 1)
			r18 = fma(r38, (-0.26061001420021057), 0.26061001420021057)
			r40 = (0.0 - r39)
			r41 = fma(r38, r40, r38)
			r40 = (r23 * 0)
			r23 = (r21 * 0)
			r21 = (r24 * 0)
			r24 = (r3 >= 0.40999999642372131)
			r38 = (r24 and 1.0 or 0.0)
			r24 = fma(r16, r41, r26)
			r16 = fma(r15, r41, r22)
			r15 = fma(r40, 2.0, 0)
			r40 = fma(r23, 2.0, 0.087266460061073303)
			r23 = fma(r21, 2.0, 0)
			r21 = (0.0 - r38)
			r22 = fma(r39, r21, r39)
			r39 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r42 = fma(r27, (-14.285715745420021), 14.285715745420021)
			r27 = (r3 >= 0.69999998807907104)
			r43 = (r27 and 1.0 or 0.0)
			r27 = fma(r25, r41, r18)
			r41 = (r37 * 0)
			r37 = (r33 * 0)
			r33 = fma(r12, r22, r24)
			r24 = (0.0 - r43)
			r12 = fma(r38, r24, r38)
			r24 = fma(r30, r22, r16)
			r30 = fma(r32, r22, r27)
			r22 = A.ScaleAttr[2]
			r32 = (r31 * 0)
			r31 = (r15 * r37)
			r27 = fma(r20, r12, r33)
			r20 = A.ScaleAttr[3]
			r33 = (r23 * r41)
			r16 = fma(r29, r12, r30)
			r30 = fma(r28, r12, r24)
			r28 = (r40 * r32)
			r24 = fma(r31, (-2.0), r15)
			r15 = (r3 >= 1)
			r3 = (r15 and 1.0 or 0.0)
			r15 = fma(r33, (-2.0), r23)
			r23 = A.LocalVecAttr[1]
			r33 = A.LocalVecAttr[2]
			r31 = A.LocalVecAttr[3]
			r12 = (r1 + D[2][4])
			r1 = (r41 * r21)
			r41 = (r37 * r39)
			r37 = fma(r28, (-2.0), r40)
			r40 = (0.0 - r3)
			r28 = fma(r43, r40, r43)
			r40 = (r32 * r26)
			r32 = fma(r1, (-2.0), r21)
			r1 = fma(r41, (-2.0), r39)
			r39 = fma(r34, r28, r27)
			r27 = fma(r35, r28, r30)
			r30 = fma(r36, r28, r16)
			r28 = fma(r40, (-2.0), r26)
			r40 = (r14 + (-0.5))
			r14 = (r19 + (-0.5))
			r19 = (r17 + (-0.5))
			r17 = (r12 * (-0.20091268601874812))
			r26 = exp2(r17)
			r17 = fma((-7.1807064481004215), r26, 7.1807064481004215)
			r26 = (0.0 - r17)
			r17 = (r12 + r26)
			r26 = (r17 * 7.692307974459867)
			r17 = (r26 * 0)
			r26 = (r17 * 0)
			r16 = (r17 * (-1))
			r36 = (r17 * 0)
			r17 = (r12 * (-0.20091268601874812))
			r12 = exp2(r17)
			r17 = fma(r12, (-7.692307974459867), 7.692307974459867)
			r12 = fma(r14, 6.2831854820251465, r28)
			r28 = A.ScaleAttr[4]
			r14 = fma(r40, 0, r1)
			r1 = fma(r19, 0, r32)
			r32 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r40 = A.LocalPosAttr[3]
			r35 = fma(r17, r23, r26)
			r23 = fma(r17, r33, r16)
			r16 = fma(r17, r31, r36)
			r31 = fma(r3, 1, r30)
			r30 = fma(r37, r42, r12)
			r12 = fma(r24, r42, r14)
			r24 = fma(r15, r42, r1)
			r15 = fma(r3, 1, r39)
			r39 = fma(r3, 1, r27)
			r3 = (r31 * r20)
			r20 = cos(r30)
			r31 = (r13 * r15)
			K[7] = sin(r30)
			r30 = cos(r12)
			K[26] = (r3 * D[3][4])
			r3 = sin(r12)
			r12 = (r39 * r22)
			r22 = sin(r24)
			r39 = cos(r24)
			K[8] = (r31 * D[3][2])
			r31 = A.EmtMat0Attr[4]
			r24 = fma(r35, r28, r32)
			r35 = fma(r23, r28, r19)
			r19 = fma(r16, r28, r40)
			K[15] = (r12 * D[3][3])
			K[14] = (r20 * r30)
			r12 = (r3 * r22)
			r28 = (r30 * r39)
			K[20] = (r20 * r39)
			r40 = (r3 * r39)
			r39 = (r30 * r22)
			K[23] = fma(K[7], r28, r12)
			r30 = (r20 * r22)
			K[28] = (r20 * r3)
			r20 = (0.0 - r39)
			K[27] = fma(K[7], r40, r20)
			r20 = (0.0 - r40)
			r40 = fma(K[7], r39, r20)
			r20 = (r24 * r4)
			r4 = A.EmtMat1Attr[4]
			K[10] = (0.0 - r30)
			r30 = fma(K[7], r12, r28)
			K[13] = (0.0 - r40)
			r40 = (r24 * r6)
			r6 = A.EmtMat2Attr[4]
			r28 = (r24 * r9)
			r9 = fma(r35, r2, r20)
			K[18] = (0.0 - r30)
			r30 = fma(r35, r7, r40)
			r40 = fma(r19, r5, r9)
			r5 = fma(r19, r8, r30)
			r30 = fma(r35, r10, r28)
			K[22] = (r40 + r31)
			r31 = fma(r19, r11, r30)
			K[19] = (r5 + r4)
			K[11] = (r31 + r6)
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
			r8 = fma(0.5, (-0.15000000596046448), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[26] * r7)
			r7 = (K[8] * r6)
			r6 = (0.0 - r5)
			r9 = (K[7] * r6)
			r6 = (K[15] * r8)
			r8 = (K[14] * r5)
			r10 = fma(r7, K[20], r9)
			r9 = fma(r7, K[23], r8)
			r8 = fma(r6, K[10], r10)
			r10 = (K[28] * r5)
			r11 = (0.0 * r5)
			r5 = fma(r6, K[13], r9)
			r9 = (0.0 + r8)
			r8 = fma(r7, K[27], r10)
			r10 = (0.0 + r5)
			r5 = fma(0.0, r7, r11)
			r7 = (r9 * K[29])
			r11 = fma(r6, K[18], r8)
			r8 = (r9 * K[16])
			r12 = (0.0 - r6)
			r6 = fma(0.0, r12, r5)
			r5 = fma(r10, K[25], r7)
			r7 = (0.0 + r11)
			r11 = (r9 * K[30])
			r9 = fma(r10, K[12], r8)
			r8 = fma(r7, K[24], r5)
			r5 = (r6 + 1.0)
			r6 = fma(r10, K[9], r11)
			r11 = fma(r7, K[17], r9)
			r9 = fma(K[22], r5, r8)
			r8 = fma(r7, K[21], r6)
			r7 = fma(K[19], r5, r11)
			r11 = (r9 * W[11][1])
			r6 = (r9 * W[10][1])
			r10 = (r9 * W[8][1])
			r12 = (r9 * W[9][1])
			r9 = fma(K[11], r5, r8)
			r5 = fma(r7, W[11][2], r11)
			r11 = fma(r7, W[10][2], r6)
			r6 = fma(r7, W[8][2], r10)
			r10 = fma(r7, W[9][2], r12)
			r12 = fma(r9, W[11][3], r5)
			r5 = fma(r9, W[10][3], r11)
			r11 = fma(r9, W[8][3], r6)
			r6 = fma(r9, W[9][3], r10)
			r9 = (r12 + W[11][4])
			r12 = (r5 + W[10][4])
			r5 = (r11 + W[8][4])
			r11 = (r6 + W[9][4])
			r2 = r5
			r3 = r11
			r1 = r12
			r4 = r9
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

