-- oink.industries
-- lua source: lua/zarev/vp/za0157/ew0157_fall__rockdebris_mideam.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45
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
			r13 = (r17 > 0.0)
			r17 = (r19 > 0.0)
			r21 = mn(0.0, r14)
			r22 = r15
			r23 = r19
			r19 = r16
			if r20 then
				r24 = rsq(r15)
				r22 = r24
			end
			if r13 then
				r24 = rsq(r16)
				r16 = r24
			else
				r16 = 0
			end
			r24 = r16
			if r17 then
				r16 = rsq(r18)
				r18 = r16
			else
				r18 = 0
			end
			r16 = r18
			r18 = (r21 + (-0.0))
			r21 = clamp(r18, 0.0, 1.0)
			if (not r13) then
				r24 = 0
			end
			K[20] = r24
			if (not r17) then
				r16 = 0
			end
			K[12] = r16
			if (not r17) then
				r23 = 0
			end
			r18 = (r21 + r12)
			K[13] = r23
			if r20 then
				r23 = (r22 * r4)
				K[28] = r23
			else
				K[28] = 0
			end
			if r20 then
				r23 = (r22 * r6)
				K[9] = r23
			else
				K[9] = 0
			end
			if r13 then
				r23 = (r24 * r2)
				K[7] = r23
			else
				K[7] = 0
			end
			if r13 then
				r23 = (r24 * r7)
				K[23] = r23
			else
				K[23] = 0
			end
			if r17 then
				r23 = (r16 * r5)
				r19 = r23
			end
			K[22] = r19
			if r17 then
				r19 = (r16 * r8)
				K[13] = r19
			end
			if r20 then
				r20 = (r22 * r9)
				K[30] = r20
			else
				K[30] = 0
			end
			if r13 then
				r13 = (r24 * r10)
				K[20] = r13
			end
			if r17 then
				r13 = (r16 * r11)
				K[12] = r13
			end
			if (not r17) then
				K[22] = 0
			end
			r17 = (1.0 / r3)
			r3 = (r1 * r17)
			r17 = A.RandomAttr[2]
			r13 = A.RandomAttr[3]
			r16 = (r14 + r17)
			r24 = (r17 + r13)
			r20 = (r14 + r13)
			r22 = fma(r16, 0.5, (-0.5))
			r16 = fma(r24, 0.5, (-0.5))
			r24 = fma(r20, 0.5, (-0.5))
			r20 = (r14 * 2.0)
			r19 = floor(r20)
			r20 = (r3 + 0)
			r23 = (r19 > 0.0)
			r21 = (r23 and 1.0 or 0.0)
			r23 = (r17 * 2.0)
			r12 = (r3 + (-0.9100000262260437))
			r15 = floor(r23)
			r23 = fma(r20, 0.095515175116181641, 0.48532998561859131)
			r25 = (r19 < 0.0)
			r19 = (r25 and 1.0 or 0.0)
			r25 = (r13 * 2.0)
			r26 = fma(r20, 0.095515175116181641, 0.48532998561859131)
			r27 = floor(r25)
			r25 = fma(r20, 0.095515175116181641, 0.48532998561859131)
			r20 = (0.0 - r19)
			r19 = (r20 + r21)
			r20 = (r3 + (-0.33000001311302185))
			r21 = (r3 + (-0.56000000238418579))
			r28 = fma(0, r20, 0.51684999465942383)
			r29 = fma(0, r20, 0.51684999465942383)
			r30 = fma(0, r20, 0.51684999465942383)
			r20 = fma((-0.29065217842001062), r21, 0.51684999465942383)
			r31 = fma((-0.29065217842001062), r21, 0.51684999465942383)
			r32 = fma((-0.29065217842001062), r21, 0.51684999465942383)
			r21 = (r15 < 0.0)
			r33 = (r21 and 1.0 or 0.0)
			r21 = (r3 + (-0.79000002145767212))
			r34 = (r15 > 0.0)
			r15 = (r34 and 1.0 or 0.0)
			r34 = fma((-2.777778587223807), r12, 0.25)
			r35 = (r27 < 0.0)
			r36 = (r35 and 1.0 or 0.0)
			r35 = fma((-2.777778587223807), r12, 0.25)
			r37 = (r27 > 0.0)
			r27 = (r37 and 1.0 or 0.0)
			r37 = fma((-1.6666665010982156), r21, 0.44999998807907104)
			r38 = fma((-1.6666665010982156), r21, 0.44999998807907104)
			r39 = fma((-1.6666665010982156), r21, 0.44999998807907104)
			r21 = (0.0 - r33)
			r33 = (r21 + r15)
			r15 = (0.0 - r36)
			r36 = (r15 + r27)
			r27 = (r3 >= 0)
			r15 = (r27 and 1.0 or 0.0)
			r27 = fma((-2.777778587223807), r12, 0.25)
			r12 = (r3 >= 0.33000001311302185)
			r21 = (r12 and 1.0 or 0.0)
			r12 = (r1 * (-0.014499555797527194))
			r40 = fma(r15, (-0.48532998561859131), 0.48532998561859131)
			r41 = (r16 * 0.069813169538974762)
			r16 = (r22 * 0.069813169538974762)
			r22 = fma(r15, (-0.48532998561859131), 0.48532998561859131)
			r42 = fma(r15, (-0.48532998561859131), 0.48532998561859131)
			r43 = (0.0 - r21)
			r44 = fma(r15, r43, r15)
			r43 = (r24 * 0.069813169538974762)
			r24 = fma(r41, 2.0, 0.069813169538974762)
			r41 = exp2(r12)
			r12 = fma(r16, 2.0, 0.069813169538974762)
			r16 = fma(r26, r44, r42)
			r42 = fma(r25, r44, r40)
			r25 = fma(r43, 2.0, 0.069813169538974762)
			r43 = fma(r23, r44, r22)
			r44 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r40 = (r33 * 1)
			r33 = (r3 >= 0.56000000238418579)
			r26 = (r33 and 1.0 or 0.0)
			r33 = (r36 * 1)
			r36 = fma(r41, (-100.00009536752259), 100.00009536752259)
			r41 = (0.0 - r26)
			r15 = fma(r21, r41, r21)
			r21 = (r3 >= 0.79000002145767212)
			r41 = (r21 and 1.0 or 0.0)
			r21 = (r12 * r40)
			r45 = fma(r28, r15, r43)
			r28 = fma(r29, r15, r16)
			r16 = (0.0 - r41)
			r29 = fma(r26, r16, r26)
			r16 = fma(r30, r15, r42)
			r15 = (r19 * 1)
			r19 = (r3 >= 0.9100000262260437)
			r30 = (r19 and 1.0 or 0.0)
			r19 = fma(r20, r29, r45)
			r45 = fma(r31, r29, r28)
			r28 = fma(r32, r29, r16)
			r29 = (r1 + D[2][4])
			r1 = (r25 * r15)
			r16 = (r24 * r33)
			r32 = fma(r21, (-2.0), r12)
			r21 = (r15 * r23)
			r15 = (r33 * r22)
			r33 = (0.0 - r30)
			r12 = fma(r41, r33, r41)
			r33 = fma(r1, (-2.0), r25)
			r25 = fma(r16, (-2.0), r24)
			r16 = (r40 * r44)
			r40 = fma(r15, (-2.0), r22)
			r15 = fma(r39, r12, r28)
			r28 = fma(r21, (-2.0), r23)
			r21 = fma(r37, r12, r19)
			r37 = fma(r16, (-2.0), r44)
			r44 = fma(r38, r12, r45)
			r38 = (r29 * (-0.074000599547213899))
			r45 = exp2(r38)
			r38 = fma((-19.495720694526682), r45, 19.495720694526682)
			r45 = (0.0 - r38)
			r38 = (r29 + r45)
			r45 = (r38 * 19.999995231629555)
			r38 = (r45 * 0.0024999999441206455)
			r45 = (r38 * 0)
			r12 = (r38 * (-1))
			r16 = (r38 * 0)
			r38 = (r29 * (-0.074000599547213899))
			r29 = exp2(r38)
			r38 = fma(r29, (-19.999995231629555), 19.999995231629555)
			r29 = (r3 >= 1)
			r3 = (r29 and 1.0 or 0.0)
			r29 = A.LocalVecAttr[1]
			r19 = A.LocalVecAttr[2]
			r23 = A.LocalVecAttr[3]
			r39 = (r12 * K[23])
			r22 = A.ScaleAttr[4]
			r24 = (r12 * K[13])
			r1 = (0.0 - r3)
			r41 = fma(r30, r1, r30)
			r30 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r20 = (r12 * K[9])
			r12 = (r14 + (-0.5))
			r14 = (r13 + (-0.5))
			r13 = (r17 + (-0.5))
			r17 = fma(r45, K[7], r39)
			r39 = fma(r35, r41, r44)
			r35 = A.ScaleAttr[3]
			r44 = fma(r45, K[28], r20)
			r20 = fma(r45, K[22], r24)
			r24 = fma(r14, 6.2831854820251465, r28)
			r28 = fma(r13, 6.2831854820251465, r40)
			r40 = fma(r12, 6.2831854820251465, r37)
			r12 = fma(r16, K[20], r17)
			r17 = fma(r16, K[30], r44)
			r44 = fma(r34, r41, r21)
			r34 = A.ScaleAttr[2]
			r21 = fma(r16, K[12], r20)
			r16 = fma(r33, r36, r24)
			r24 = fma(r25, r36, r28)
			r25 = fma(r27, r41, r15)
			r15 = fma(r38, r29, r17)
			r29 = fma(r32, r36, r40)
			r32 = fma(r38, r19, r12)
			r19 = fma(r38, r23, r21)
			r23 = fma(r3, 0, r44)
			r44 = fma(r3, 0, r39)
			r39 = cos(r16)
			r38 = sin(r16)
			r16 = fma(r3, 0, r25)
			r3 = cos(r24)
			r25 = fma(r15, r22, r30)
			r15 = sin(r24)
			r24 = fma(r32, r22, r1)
			r1 = cos(r29)
			r32 = fma(r19, r22, r31)
			r31 = (r25 * r6)
			K[11] = sin(r29)
			r29 = (r16 * r35)
			r16 = (r18 * r23)
			r18 = (r25 * r9)
			r9 = (r25 * r4)
			r25 = (r44 * r34)
			r44 = (r3 * r38)
			r34 = (r39 * r15)
			K[15] = (r29 * D[3][4])
			r29 = (r39 * r3)
			K[14] = (r1 * r3)
			K[18] = (r16 * D[3][2])
			r16 = (r15 * r38)
			r3 = fma(r24, r10, r18)
			r18 = fma(r24, r7, r31)
			r31 = fma(r24, r2, r9)
			r9 = (0.0 - r44)
			K[21] = fma(K[11], r34, r9)
			K[26] = (r25 * D[3][3])
			K[27] = (r1 * r39)
			K[25] = fma(K[11], r29, r16)
			K[24] = fma(K[11], r16, r29)
			r16 = fma(r32, r11, r3)
			r3 = fma(r32, r8, r18)
			K[8] = (r1 * r38)
			r38 = (0.0 - r34)
			K[29] = fma(K[11], r44, r38)
			K[10] = (r1 * r15)
			r15 = A.EmtMat1Attr[4]
			r1 = A.EmtMat0Attr[4]
			r44 = A.EmtMat2Attr[4]
			r38 = fma(r32, r5, r31)
			K[19] = (r38 + r1)
			K[17] = (r3 + r15)
			K[16] = (r16 + r44)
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
			r6 = (K[15] * r7)
			r7 = (K[18] * r8)
			r8 = (K[21] * r6)
			r9 = (K[26] * r5)
			r5 = (K[27] * r6)
			r10 = fma(K[24], r7, r8)
			r8 = (K[25] * r6)
			r11 = (0.0 * r6)
			r6 = fma(K[8], r7, r5)
			r5 = (0.0 - r9)
			r12 = fma(K[10], r5, r10)
			r10 = fma(K[29], r7, r8)
			r8 = fma(0.0, r7, r11)
			r11 = fma(K[11], r9, r6)
			r6 = (0.0 + r12)
			r12 = (0.0 - r9)
			r7 = fma(K[14], r12, r10)
			r12 = (0.0 - r9)
			r9 = fma(0.0, r12, r8)
			r8 = (0.0 + r11)
			r11 = (r6 * K[28])
			r12 = (r6 * K[9])
			r10 = (0.0 + r7)
			r7 = (r6 * K[30])
			r6 = fma(r8, K[7], r11)
			r11 = fma(r8, K[23], r12)
			r12 = (r9 + 1.0)
			r9 = fma(r10, K[22], r6)
			r6 = fma(r8, K[20], r7)
			r8 = fma(r10, K[13], r11)
			r11 = fma(K[19], r12, r9)
			r9 = fma(r10, K[12], r6)
			r6 = fma(K[17], r12, r8)
			r8 = (r11 * W[11][1])
			r10 = (r11 * W[10][1])
			r7 = (r11 * W[8][1])
			r5 = (r11 * W[9][1])
			r11 = fma(K[16], r12, r9)
			r9 = fma(r6, W[11][2], r8)
			r8 = fma(r6, W[10][2], r10)
			r10 = fma(r6, W[8][2], r7)
			r7 = fma(r6, W[9][2], r5)
			r5 = fma(r11, W[11][3], r9)
			r9 = fma(r11, W[10][3], r8)
			r8 = fma(r11, W[8][3], r10)
			r10 = fma(r11, W[9][3], r7)
			r7 = (r5 + W[11][4])
			r5 = (r9 + W[10][4])
			r9 = (r8 + W[8][4])
			r8 = (r10 + W[9][4])
			r2 = r9
			r4 = r8
			r1 = r5
			r3 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

