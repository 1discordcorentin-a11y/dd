-- oink.industries
-- lua source: lua/zarev/vp/za0370/ew0370_warp_main__rock.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
		K[5] = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r1 = trunc(r3)
		r3 = toint(r1)
		K[6] = (K[5] >= r3)
		K[7] = (not K[6])
		if K[6] then
			r1 = W[18][2]
		else
			r1 = 0
		end
		if K[6] then
			r2 = (r1 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[7]) then
		else
			K[44] = A.EmtMat0Attr[1]
			K[9] = A.EmtMat0Attr[2]
			K[38] = A.EmtMat0Attr[3]
			K[30] = A.EmtMat1Attr[1]
			K[45] = A.EmtMat1Attr[2]
			K[8] = A.EmtMat1Attr[3]
			K[17] = A.EmtMat2Attr[1]
			K[39] = A.EmtMat2Attr[2]
			K[42] = A.EmtMat2Attr[3]
			r2 = A.ScaleAttr[1]
			r1 = (K[44] * K[44])
			r4 = (K[38] * K[38])
			r5 = (K[9] * K[9])
			r6 = fma(K[30], K[30], r1)
			r1 = fma(K[8], K[8], r4)
			r4 = fma(K[45], K[45], r5)
			r5 = A.RandomAttr[1]
			r7 = fma(K[17], K[17], r6)
			r6 = fma(K[42], K[42], r1)
			r1 = sqrt(r7)
			r8 = fma(K[39], K[39], r4)
			r4 = sqrt(r6)
			r9 = sqrt(r8)
			r10 = (r1 > 0.0)
			r1 = (r4 > 0.0)
			r11 = (r9 > 0.0)
			r12 = mn(0.0, r5)
			r13 = r7
			r14 = r4
			r4 = r9
			r9 = r2
			if r10 then
				r15 = rsq(r7)
				r13 = r15
			end
			if (not r10) then
				r14 = 0
			end
			K[41] = r14
			if r1 then
				r14 = rsq(r6)
				r6 = r14
			else
				r6 = 0
			end
			r14 = r6
			if (not r10) then
				r4 = 0
			end
			K[14] = r4
			if r11 then
				r4 = rsq(r8)
				r8 = r4
			else
				r8 = 0
			end
			r4 = (r12 + (-0.0))
			r12 = clamp(r4, 0.0, 1.0)
			if (not r1) then
				r14 = 0
			end
			K[20] = r14
			r4 = (r12 + r2)
			if r10 then
				r2 = (r13 * K[44])
				K[14] = r2
			end
			if r10 then
				r2 = (r13 * K[30])
				K[41] = r2
			end
			if r1 then
				r2 = (r14 * K[38])
				K[37] = r2
			else
				K[37] = 0
			end
			if r1 then
				r2 = (r14 * K[8])
				K[10] = r2
			else
				K[10] = 0
			end
			if r10 then
				r2 = (r13 * K[17])
				r9 = r2
			end
			K[55] = r9
			if r11 then
				r9 = (r8 * K[9])
				K[16] = r9
			else
				K[16] = 0
			end
			if r11 then
				r9 = (r8 * K[45])
				K[35] = r9
			else
				K[35] = 0
			end
			if r11 then
				r11 = (r8 * K[39])
				K[40] = r11
			else
				K[40] = 0
			end
			if r1 then
				r1 = (r14 * K[42])
				K[20] = r1
			end
			if (not r10) then
				K[55] = 0
			end
			r10 = (1.0 / r3)
			r3 = (K[5] * r10)
			r10 = A.RandomAttr[2]
			r1 = A.RandomAttr[3]
			r14 = (r5 * 2.0)
			r11 = floor(r14)
			r14 = (r5 + r10)
			r8 = (r10 + r1)
			r9 = (r5 + r1)
			r2 = fma(r14, 0.5, (-0.5))
			r14 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = (r11 < 0.0)
			r13 = (r9 and 1.0 or 0.0)
			r9 = (r11 > 0.0)
			r11 = (r9 and 1.0 or 0.0)
			r9 = (K[5] + D[2][4])
			r12 = (0.0 - r13)
			r13 = (r12 + r11)
			K[21] = A.LocalVecAttr[1]
			K[23] = A.LocalVecAttr[2]
			K[43] = A.LocalVecAttr[3]
			r12 = (r10 * 2.0)
			r11 = (r1 * 2.0)
			r6 = floor(r11)
			r11 = floor(r12)
			r12 = (r3 + 0)
			r15 = (r3 + (-0.12999999523162842))
			r7 = (r3 + (-0.31000000238418579))
			r16 = fma(r12, 7.6490001549720814, 0)
			r17 = fma(r12, 7.6490001549720814, 0)
			r18 = fma(r12, 7.6490001549720814, 0)
			r12 = fma(0, r15, 0.9943699836730957)
			r19 = fma(0, r15, 0.9943699836730957)
			r20 = (r11 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(0, r15, 0.9943699836730957)
			r15 = (r11 > 0.0)
			r11 = (r15 and 1.0 or 0.0)
			r15 = (r6 < 0.0)
			r22 = (r15 and 1.0 or 0.0)
			r15 = fma(r7, (-1.4411159233463533), 0.9943699836730957)
			r23 = ((-0.029146317580716615) * r9)
			r24 = exp2(r23)
			r23 = fma((-49.498363421199251), r24, 49.498363421199251)
			r24 = (0.0 - r23)
			r23 = (r24 + r9)
			r24 = (r23 * 50.000047683761295)
			r23 = (r24 * 0.0024999999441206455)
			r24 = (r23 * 0)
			r25 = (r23 * (-1))
			r26 = (r23 * 0)
			r23 = (r25 * K[35])
			r27 = (r25 * K[41])
			r28 = (r25 * K[10])
			r25 = fma(r7, (-1.4411159233463533), 0.9943699836730957)
			r29 = fma(r7, (-1.4411159233463533), 0.9943699836730957)
			r7 = (r6 > 0.0)
			r6 = (r7 and 1.0 or 0.0)
			r7 = fma(r24, K[16], r23)
			r23 = fma(r24, K[14], r27)
			r27 = fma(r24, K[37], r28)
			r28 = (0.0 - r21)
			r21 = (r28 + r11)
			r28 = (0.0 - r22)
			r22 = (r28 + r6)
			r6 = fma(r26, K[40], r7)
			r7 = fma(r26, K[55], r23)
			r23 = fma(r26, K[20], r27)
			r26 = ((-0.029146317580716615) * r9)
			r9 = exp2(r26)
			r26 = fma(r9, (-50.000047683761295), 50.000047683761295)
			r9 = fma(r26, K[21], r7)
			r7 = (K[5] * (-0.029146317580716615))
			r27 = exp2(r7)
			r7 = fma((-49.498363421199251), r27, 49.498363421199251)
			r27 = (0.0 - r7)
			r7 = (K[5] + r27)
			r27 = (r7 * 50.000047683761295)
			r7 = (r27 * 0.0024999999441206455)
			r27 = (r7 * 0)
			r28 = (r7 * (-1))
			r11 = (r7 * 0)
			r7 = (r28 * K[35])
			r24 = (r28 * K[41])
			r30 = (r28 * K[10])
			r28 = fma(r26, K[23], r6)
			r6 = (K[5] < 0.0010000000474974513)
			r31 = fma(r27, K[16], r7)
			r7 = fma(r27, K[14], r24)
			r24 = fma(r27, K[37], r30)
			r30 = (r3 >= 0)
			r27 = (r30 and 1.0 or 0.0)
			r30 = fma(r26, K[43], r23)
			r26 = (r3 >= 0.12999999523162842)
			r23 = (r26 and 1.0 or 0.0)
			r26 = fma(r11, K[40], r31)
			r31 = fma(r11, K[55], r7)
			r7 = fma(r11, K[20], r24)
			r24 = fma(r27, 0, 0)
			r11 = (K[5] * (-0.029146317580716615))
			r32 = exp2(r11)
			r11 = fma(r32, (-50.000047683761295), 50.000047683761295)
			r32 = fma(r11, K[21], r31)
			r31 = fma(r11, K[23], r26)
			r26 = fma(r11, K[43], r7)
			K[19] = r32
			K[18] = r31
			K[36] = r26
			if r6 then
				r6 = (K[21] * K[21])
				r26 = fma(K[23], K[23], r6)
				r6 = fma(K[43], K[43], r26)
				r26 = rsq(r6)
				r6 = (r26 * K[23])
				r31 = (r26 * K[21])
				r32 = (r26 * K[43])
				r26 = fma(r6, (-0.0010000000474974513), r28)
				r6 = fma(r31, (-0.0010000000474974513), r9)
				r31 = fma(r32, (-0.0010000000474974513), r30)
				K[19] = r6
				K[18] = r26
				K[36] = r31
			end
			r31 = (0.0 - K[19])
			r26 = (r9 + r31)
			r31 = fma(r27, 0, 0)
			r6 = fma(r27, 0, 0)
			r32 = (0.0 - r23)
			r11 = fma(r27, r32, r27)
			r27 = (0.0 - K[18])
			r32 = (r28 + r27)
			r27 = (r2 * 0)
			r2 = (r26 * K[44])
			r7 = (r14 * 0)
			r14 = (r8 * 0.087266460061073303)
			r8 = (0.0 - K[36])
			r33 = (r30 + r8)
			r8 = (r26 * K[30])
			r34 = fma(r32, K[9], r2)
			r2 = (r26 * K[17])
			r26 = fma(r16, r11, r24)
			r16 = (K[5] * (-0.0072315623172004625))
			r24 = fma(r32, K[45], r8)
			r8 = fma(r7, 2.0, 0)
			r7 = fma(r33, K[38], r34)
			r34 = fma(r32, K[39], r2)
			r32 = fma(r27, 2.0, 0)
			r27 = fma(r33, K[8], r24)
			r24 = exp2(r16)
			r16 = (0.0 + r7)
			r7 = fma(r33, K[42], r34)
			K[15] = r16
			r33 = fma(r17, r11, r31)
			r31 = (0.0 + r27)
			r27 = (r16 * r16)
			r16 = (0.0 + r7)
			r7 = fma(r18, r11, r6)
			K[24] = r16
			K[52] = r31
			r11 = (r3 >= 0.31000000238418579)
			r6 = (r11 and 1.0 or 0.0)
			r11 = (r21 * 0)
			r21 = fma(r31, r31, r27)
			r31 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			r17 = (r22 * 0)
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = fma(r14, 2.0, 0.17453292012214661)
			r14 = (0.0 - r6)
			r34 = fma(r23, r14, r23)
			r23 = fma(r24, (-200.00019073504518), 200.00019073504518)
			r24 = fma(r16, r16, r21)
			r21 = (r13 * 0)
			r13 = sqrt(r24)
			r24 = (r32 * r11)
			r16 = fma(r12, r34, r26)
			r12 = (0.0 - r3)
			r26 = fma(r6, r12, r6)
			r6 = fma(r20, r34, r7)
			r7 = fma(r19, r34, r33)
			r19 = (r8 * r17)
			r34 = fma(r24, (-2.0), r32)
			r24 = fma(r15, r26, r16)
			r16 = fma(r29, r26, r6)
			r6 = (r22 * r21)
			r29 = fma(r25, r26, r7)
			r26 = fma(r19, (-2.0), r8)
			r19 = (r13 < 0.0010000000474974513)
			r13 = (r11 * r31)
			r11 = (r17 * r27)
			r17 = (r21 * r18)
			if r19 then
				r19 = (r9 * K[17])
				r21 = (r9 * K[30])
				r8 = (r9 * K[44])
				r7 = fma(r28, K[39], r19)
				r19 = fma(r28, K[45], r21)
				r21 = fma(r28, K[9], r8)
				r8 = fma(r30, K[42], r7)
				r7 = fma(r30, K[8], r19)
				r19 = fma(r30, K[38], r21)
				r21 = (0.0 + r8)
				r8 = (0.0 + r7)
				r7 = (0.0 + r19)
				K[15] = r7
				K[24] = r21
				K[52] = r8
			end
			r8 = (K[15] * K[15])
			r21 = (K[24] * K[35])
			r7 = (K[52] * K[40])
			r19 = fma(r13, (-2.0), r31)
			r31 = fma(r17, (-2.0), r18)
			r17 = A.ScaleAttr[3]
			r18 = (r5 + (-0.5))
			r5 = fma(K[52], K[52], r8)
			r8 = fma(r6, (-2.0), r22)
			r6 = fma(r11, (-2.0), r27)
			r11 = A.ScaleAttr[2]
			r27 = (r21 == r7)
			r21 = fma(r3, 0, r24)
			r24 = fma(r18, 0, r19)
			r18 = fma(K[24], K[24], r5)
			r5 = rsq(r18)
			r18 = fma(r3, 0, r29)
			r29 = fma(r34, r23, r24)
			r34 = (r10 + (-0.5))
			r10 = (r1 + (-0.5))
			r1 = fma(r3, 0, r16)
			r16 = K[40]
			r3 = K[16]
			r24 = K[35]
			if r27 then
				r19 = fma(K[20], 0.0010000000474974513, K[40])
				r16 = r19
			end
			if r27 then
				r19 = fma(K[37], 0.0010000000474974513, K[16])
				r3 = r19
			end
			if r27 then
				r27 = fma(K[10], 0.0010000000474974513, K[35])
				r24 = r27
			end
			r27 = fma(r34, 0, r6)
			r6 = fma(r10, 0, r31)
			r10 = (r5 * K[52])
			r31 = (r5 * K[24])
			r34 = (r4 * r21)
			r21 = (r5 * K[15])
			r5 = (r1 * r17)
			r17 = fma(r26, r23, r27)
			r27 = (0.0 - r16)
			r26 = (r10 * r27)
			r27 = (0.0 - r3)
			r1 = (r31 * r27)
			r27 = fma(r8, r23, r6)
			r6 = (0.0 - r24)
			r8 = (r21 * r6)
			r6 = (r18 * r11)
			r11 = (0.0 - r24)
			r24 = (0.0 - r26)
			r26 = fma(r31, r11, r24)
			r11 = cos(r17)
			r24 = (0.0 - r16)
			r16 = (0.0 - r1)
			r1 = fma(r21, r24, r16)
			r16 = sin(r17)
			K[46] = (r34 * D[3][2])
			r34 = (0.0 - r3)
			r3 = (0.0 - r8)
			r8 = fma(r10, r34, r3)
			K[48] = (r6 * D[3][3])
			r6 = cos(r29)
			r3 = (r26 * r26)
			r34 = sin(r29)
			K[50] = (r5 * D[3][4])
			r5 = cos(r27)
			r29 = fma(r1, r1, r3)
			r3 = sin(r27)
			r27 = fma(r8, r8, r29)
			r29 = rsq(r27)
			r27 = (r11 * r34)
			r17 = (r6 * r16)
			r24 = (r11 * r6)
			r18 = (r34 * r16)
			r23 = (r6 * r5)
			r6 = (r11 * r5)
			r11 = (r34 * r5)
			r34 = (0.0 - r17)
			r4 = fma(r3, r27, r34)
			r34 = (0.0 - r27)
			r27 = fma(r3, r17, r34)
			r17 = fma(r3, r24, r18)
			r34 = fma(r3, r18, r24)
			r18 = (r16 * r5)
			r5 = (r8 * r29)
			r8 = (r26 * r29)
			r26 = (r1 * r29)
			r1 = (r17 * r21)
			r29 = (r17 * r10)
			r16 = (r17 * r31)
			r17 = (r23 * r21)
			r24 = (r10 * r5)
			r19 = (r31 * r8)
			r7 = fma(r6, r8, r1)
			r1 = fma(r6, r26, r29)
			r29 = fma(r6, r5, r16)
			r16 = (r23 * r10)
			r6 = (0.0 - r8)
			r22 = fma(r3, r6, r17)
			r17 = (0.0 - r24)
			r24 = fma(r31, r26, r17)
			r17 = (r23 * r31)
			r23 = (r27 * r10)
			r6 = (r21 * r26)
			r13 = (r27 * r21)
			r25 = (0.0 - r19)
			r19 = fma(r21, r5, r25)
			r25 = (0.0 - r26)
			r21 = fma(r3, r25, r16)
			K[51] = fma(r11, r24, r22)
			r22 = (0.0 - r5)
			r16 = fma(r3, r22, r17)
			r3 = A.ScaleAttr[4]
			r22 = (r27 * r31)
			r27 = A.LocalPosAttr[1]
			r31 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r25 = fma(r18, r26, r23)
			r26 = (0.0 - r6)
			r6 = fma(r10, r8, r26)
			r10 = fma(r18, r8, r13)
			K[49] = fma(r4, r24, r7)
			K[31] = fma(r11, r19, r21)
			r21 = fma(r18, r5, r22)
			K[29] = fma(r11, r6, r16)
			K[47] = fma(r34, r24, r10)
			K[28] = fma(r4, r19, r1)
			K[27] = fma(r4, r6, r29)
			K[25] = fma(r34, r19, r25)
			K[33] = fma(r34, r6, r21)
			r34 = fma(r9, r3, r27)
			r27 = A.EmtMat2Attr[4]
			r9 = fma(r28, r3, r31)
			r31 = A.EmtMat1Attr[4]
			K[22] = fma(r30, r3, r17)
			r30 = A.EmtMat0Attr[4]
			r3 = (r34 * K[17])
			r17 = (r34 * K[30])
			r28 = (r34 * K[44])
			r34 = fma(r9, K[39], r3)
			r3 = fma(r9, K[9], r28)
			r28 = fma(r9, K[45], r17)
			r9 = fma(K[22], K[42], r34)
			r34 = fma(K[22], K[8], r28)
			K[13] = fma(K[22], K[38], r3)
			K[54] = (r9 + r27)
			K[11] = (r34 + r31)
			K[12] = (K[13] + r30)
			r30 = (0.0 - W[17][1])
			r31 = (K[12] + r30)
			r30 = (0.0 - W[17][2])
			r34 = (K[11] + r30)
			r30 = (r31 * r31)
			r31 = fma(r34, r34, r30)
			r34 = (0.0 - W[17][3])
			r30 = (K[54] + r34)
			r34 = fma(r30, r30, r31)
			r30 = sqrt(r34)
			r34 = mn(r30, 0.5)
			K[53] = (r34 * 2)
			K[34] = (0.0 - K[12])
			K[32] = (0.0 - K[11])
			K[26] = (0.0 - K[54])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[6] then
			r1 = i2f(K[4])
		end
		if (not K[7]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = K[15]
			r9 = K[52]
			r10 = K[24]
			r11 = (K[48] * r8)
			r8 = (K[46] * r6)
			r6 = (K[50] * r7)
			r7 = (r11 * K[51])
			r12 = (r11 * K[31])
			r13 = fma(r8, K[49], r7)
			r7 = (r11 * K[29])
			r11 = fma(r8, K[28], r12)
			r12 = fma(r6, K[47], r13)
			r13 = fma(r8, K[27], r7)
			r8 = fma(r6, K[25], r11)
			r11 = (0.0 + r12)
			r12 = fma(r6, K[33], r13)
			r13 = (0.0 + r8)
			r8 = (r11 * r11)
			r6 = (0.0 + r12)
			r12 = fma(r13, r13, r8)
			r8 = fma(r6, r6, r12)
			r12 = sqrt(r8)
			r7 = (K[54] + r6)
			r14 = (r12 > 0.0)
			r12 = (K[12] + r11)
			r15 = (K[11] + r13)
			r16 = K[13]
			r17 = K[49]
			r18 = K[25]
			r19 = K[22]
			r20 = r12
			r21 = r15
			r22 = r7
			if r14 then
				r14 = (0.0 < D[2][4])
				if r14 then
					r16 = D[2][4]
				end
				if r14 then
					r23 = (1.0 / r16)
					r17 = r23
				end
				r23 = r17
				if r14 then
					r16 = (r17 * K[15])
					r18 = r16
				end
				r16 = r18
				if r14 then
					r18 = (r17 * K[52])
					r19 = r18
				end
				r18 = r19
				if r14 then
					r19 = (r17 * K[24])
					r23 = r19
				end
				r19 = r23
				if (not r14) then
					r14 = (K[5] + 1.0)
					r23 = ((-0.029146317580716615) * r14)
					r17 = exp2(r23)
					r23 = fma((-49.498363421199251), r17, 49.498363421199251)
					r17 = (0.0 - r23)
					r23 = (r14 + r17)
					r17 = (r23 * 50.000047683761295)
					r23 = (r17 * 0.0024999999441206455)
					r17 = (r23 * 0)
					r24 = (r23 * (-1))
					r25 = (r23 * 0)
					r23 = (r24 * K[41])
					r26 = (r24 * K[10])
					r27 = (r24 * K[35])
					r24 = fma(r17, K[14], r23)
					r23 = fma(r17, K[37], r26)
					r26 = fma(r17, K[16], r27)
					r17 = fma(r25, K[55], r24)
					r24 = ((-0.029146317580716615) * r14)
					r14 = exp2(r24)
					r24 = fma(r14, (-50.000047683761295), 50.000047683761295)
					r14 = fma(r25, K[40], r26)
					r26 = fma(r24, K[21], r17)
					r17 = fma(r25, K[20], r23)
					r23 = fma(r24, K[23], r14)
					r14 = (0.0 - K[19])
					r25 = (r26 + r14)
					r14 = fma(r24, K[43], r17)
					r17 = (0.0 - K[18])
					r24 = (r23 + r17)
					r23 = (r25 * K[44])
					r17 = (r25 * K[30])
					r26 = (r25 * K[17])
					r25 = (0.0 - K[36])
					r27 = (r14 + r25)
					r14 = fma(r24, K[9], r23)
					r23 = fma(r24, K[45], r17)
					r17 = fma(r24, K[39], r26)
					r24 = fma(r27, K[38], r14)
					r14 = fma(r27, K[8], r23)
					r23 = fma(r27, K[42], r17)
					r17 = (0.0 + r24)
					r24 = (0.0 + r14)
					r14 = (0.0 + r23)
					r5 = r17
					r9 = r24
					r10 = r14
					r16 = r17
					r19 = r14
					r18 = r24
				end
				r24 = (r5 * r5)
				r14 = rsq(r8)
				r8 = fma(r9, r9, r24)
				r24 = fma(r10, r10, r8)
				r8 = (r11 * r14)
				r11 = sqrt(r24)
				r17 = (r13 * r14)
				r13 = (r6 * r14)
				r6 = (r11 > 0.0)
				if r6 then
					r6 = (r16 * 0.30000001192092896)
					r16 = rsq(r24)
					r24 = (r16 * r5)
					r5 = (r16 * r9)
					r9 = (r8 * r24)
					r24 = (r16 * r10)
					r10 = fma(r17, r5, r9)
					r17 = (r19 * 0.30000001192092896)
					r19 = fma(r13, r24, r10)
					r13 = (r18 * 0.30000001192092896)
					r18 = fma(r19, r6, r12)
					r12 = fma(r19, r13, r15)
					r15 = fma(r19, r17, r7)
					r20 = r18
					r21 = r12
					r22 = r15
				end
			end
			r15 = (K[34] + r20)
			r20 = fma(K[53], r15, K[12])
			r15 = (K[32] + r21)
			r21 = (K[26] + r22)
			r22 = fma(K[53], r15, K[11])
			r15 = fma(K[53], r21, K[54])
			r21 = (r20 * W[1][1])
			r12 = (r20 * W[3][1])
			r18 = (r20 * W[0][1])
			r17 = fma(r22, W[1][2], r21)
			r21 = fma(r22, W[3][2], r12)
			r12 = fma(r22, W[0][2], r18)
			r18 = (r20 * W[2][1])
			r7 = fma(r22, W[2][2], r18)
			r18 = (r20 * W[9][1])
			r19 = fma(r15, W[2][3], r7)
			r7 = (r20 * W[11][1])
			r13 = (r20 * W[8][1])
			r20 = fma(r22, W[9][2], r18)
			r18 = fma(r22, W[11][2], r7)
			r7 = fma(r22, W[8][2], r13)
			r13 = fma(r15, W[1][3], r17)
			r17 = fma(r15, W[0][3], r12)
			r12 = fma(r15, W[3][3], r21)
			r21 = fma(r15, W[11][3], r18)
			r18 = fma(r15, W[9][3], r20)
			r20 = fma(r15, W[8][3], r7)
			r7 = (r17 + W[0][4])
			r17 = (r13 + W[1][4])
			r13 = (r7 * W[7][1])
			r15 = (r19 + W[2][4])
			r19 = (r7 * W[6][1])
			r7 = fma(r17, W[7][2], r13)
			r13 = (r15 + 0)
			r15 = fma(r17, W[6][2], r19)
			r17 = (r12 + W[3][4])
			r12 = fma(r13, W[7][3], r7)
			r7 = fma(r13, W[6][3], r15)
			r15 = fma(r17, W[7][4], r12)
			r12 = (1.0 / r15)
			r15 = fma(r17, W[6][4], r7)
			r17 = (r15 * r12)
			r12 = (r21 + W[11][4])
			r21 = (r18 + W[9][4])
			r18 = (r20 + W[8][4])
			r20 = (r12 * r17)
			r3 = r18
			r4 = r21
			r1 = r20
			r2 = r12
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

