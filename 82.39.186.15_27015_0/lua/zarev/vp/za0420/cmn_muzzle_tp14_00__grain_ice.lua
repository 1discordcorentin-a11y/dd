-- oink.industries
-- lua source: lua/zarev/vp/za0420/cmn_muzzle_tp14_00__grain_ice.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			K[49] = A.EmtMat0Attr[1]
			K[18] = A.EmtMat0Attr[2]
			K[16] = A.EmtMat0Attr[3]
			K[23] = A.EmtMat1Attr[1]
			K[14] = A.EmtMat1Attr[2]
			K[8] = A.EmtMat1Attr[3]
			K[21] = A.EmtMat2Attr[1]
			K[15] = A.EmtMat2Attr[2]
			K[43] = A.EmtMat2Attr[3]
			r2 = A.RandomAttr[1]
			r1 = (K[49] * K[49])
			r4 = (K[18] * K[18])
			r5 = (K[16] * K[16])
			r6 = fma(K[23], K[23], r1)
			r1 = fma(K[14], K[14], r4)
			r4 = fma(K[8], K[8], r5)
			r5 = fma(K[21], K[21], r6)
			r6 = fma(K[15], K[15], r1)
			r1 = sqrt(r5)
			r7 = fma(K[43], K[43], r4)
			r4 = sqrt(r6)
			r8 = mn(0.0, r2)
			r9 = sqrt(r7)
			r10 = (r8 + (-0.0))
			r8 = clamp(r10, 0.0, 1.0)
			r10 = (r1 > 0.0)
			r1 = A.ScaleAttr[1]
			r11 = (r4 > 0.0)
			r12 = (r9 > 0.0)
			r13 = r9
			r9 = r4
			if r10 then
				r4 = rsq(r5)
				r5 = r4
			else
				r5 = 0
			end
			r4 = r5
			if (not r10) then
				r4 = 0
			end
			K[44] = r4
			if r11 then
				r5 = rsq(r6)
				r6 = r5
			else
				r6 = 0
			end
			r5 = r6
			if (not r10) then
				r13 = 0
			end
			K[9] = r13
			if r12 then
				r13 = rsq(r7)
				r7 = r13
			else
				r7 = 0
			end
			r13 = r7
			if (not r10) then
				r9 = 0
			end
			K[37] = r9
			if (not r11) then
				r5 = 0
			end
			K[24] = r5
			if (not r12) then
				r13 = 0
			end
			K[25] = r13
			r9 = (r8 + r1)
			if r10 then
				r8 = (r4 * K[49])
				K[37] = r8
			end
			if r10 then
				r8 = (r4 * K[23])
				K[9] = r8
			end
			if r11 then
				r8 = (r5 * K[18])
				K[48] = r8
			else
				K[48] = 0
			end
			if r11 then
				r8 = (r5 * K[14])
				K[12] = r8
			else
				K[12] = 0
			end
			if r12 then
				r8 = (r13 * K[16])
				K[46] = r8
			else
				K[46] = 0
			end
			if r12 then
				r8 = (r13 * K[8])
				K[38] = r8
			else
				K[38] = 0
			end
			if r10 then
				r10 = (r4 * K[21])
				K[44] = r10
			end
			if r11 then
				r11 = (r5 * K[15])
				K[24] = r11
			end
			if r12 then
				r12 = (r13 * K[43])
				K[25] = r12
			end
			r12 = (1.0 / r3)
			r3 = (K[5] * r12)
			r12 = A.RandomAttr[2]
			r13 = A.RandomAttr[3]
			r11 = (r2 * 2.0)
			r5 = floor(r11)
			r11 = (r2 + r12)
			r10 = A.ScaleAttr[2]
			r4 = (r12 + r13)
			r8 = (r2 + r13)
			r1 = A.ScaleAttr[4]
			r7 = fma(r11, 0.5, (-0.5))
			r11 = fma(r4, 0.5, (-0.5))
			r4 = fma(r8, 0.5, (-0.5))
			r8 = (r3 + (-0.20000000298023224))
			r6 = (r3 >= 0)
			r14 = (r6 and 1.0 or 0.0)
			r6 = (r12 * 2.0)
			r15 = floor(r6)
			r6 = (r5 < 0.0)
			r16 = (r6 and 1.0 or 0.0)
			r6 = (r13 * 2.0)
			r17 = (r5 > 0.0)
			r5 = (r17 and 1.0 or 0.0)
			r17 = floor(r6)
			r6 = (r3 + 0)
			r18 = fma((-1.2500000046566129), r8, 1)
			r19 = (r15 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = fma(r14, (-1), 1)
			r21 = (r15 > 0.0)
			r15 = (r21 and 1.0 or 0.0)
			r21 = fma(r6, 4.9999999254941949, 0)
			r22 = fma((-1.2500000046566129), r8, 1)
			r23 = (0.0 - r16)
			r16 = (r23 + r5)
			r5 = fma(r6, 0, 1)
			r23 = fma(r6, 0, 1)
			r6 = fma((-1.2500000046566129), r8, 1)
			r8 = (r17 < 0.0)
			r24 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r20)
			r20 = (r8 + r15)
			r15 = (r17 > 0.0)
			r17 = (r15 and 1.0 or 0.0)
			r15 = (r7 * 0)
			r7 = (r3 >= 0.20000000298023224)
			r8 = (r7 and 1.0 or 0.0)
			r7 = (K[5] * (-0.014499555797527194))
			r25 = (0.0 - r24)
			r24 = (r25 + r17)
			r17 = fma(r14, 0, 0)
			r25 = fma(r14, (-1), 1)
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = (0.0 - r8)
			r27 = fma(r14, r26, r14)
			r14 = (r4 * 0)
			r4 = (r11 * 0)
			r11 = exp2(r7)
			r7 = fma(r15, 2.0, 0.087266460061073303)
			r15 = fma(r5, r27, r19)
			r19 = A.InitRotateAttr[1]
			r5 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r28 = fma(r23, r27, r25)
			r25 = fma(r21, r27, r17)
			r21 = A.ScaleAttr[3]
			r27 = (0.0 - r3)
			r17 = fma(r8, r27, r8)
			r8 = (r20 * 1)
			r20 = fma(r4, 2.0, 0.087266460061073303)
			r4 = fma(r14, 2.0, 0.087266460061073303)
			r14 = (r24 * 1)
			r24 = fma(r18, r17, r15)
			r15 = fma(r11, (-100.00009536752259), 100.00009536752259)
			r11 = fma(r6, r17, r28)
			r28 = fma(r22, r17, r25)
			r22 = (r7 * r8)
			r17 = (r16 * 1)
			r16 = fma(r3, 0, r24)
			r24 = fma(r3, 0, r11)
			r11 = fma(r3, 0, r28)
			K[45] = A.LocalVecAttr[1]
			K[39] = A.LocalVecAttr[2]
			K[47] = A.LocalVecAttr[3]
			r28 = fma(r22, (-2.0), r7)
			r22 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r3 = A.LocalPosAttr[3]
			r25 = (K[5] + D[2][4])
			r6 = (r20 * r14)
			r18 = (r14 * r5)
			r14 = (r9 * r16)
			r9 = (r4 * r17)
			r16 = (r8 * r19)
			r8 = (r17 * r26)
			r17 = (r11 * r10)
			r10 = fma(r6, (-2.0), r20)
			r20 = fma(r9, (-2.0), r4)
			r4 = fma(r16, (-2.0), r19)
			r19 = fma(r18, (-2.0), r5)
			r18 = fma(r8, (-2.0), r26)
			r26 = (r24 * r21)
			r24 = (r2 + (-0.5))
			r2 = (r12 + (-0.5))
			r12 = (r13 + (-0.5))
			r13 = ((-0.28630419774073745) * r25)
			r21 = exp2(r13)
			r13 = fma((-5.0390285276446809), r21, 5.0390285276446809)
			r21 = (0.0 - r13)
			r13 = (r21 + r25)
			r21 = (r13 * 5.5555553347976208)
			r13 = (r21 * 0.00050000002374872565)
			r21 = (r13 * 0)
			r8 = (r13 * (-1))
			r5 = (r13 * 0)
			r13 = (r8 * K[12])
			r16 = (r8 * K[38])
			r9 = (r8 * K[9])
			r8 = fma(r2, 6.2831854820251465, r19)
			r19 = fma(r24, 6.2831854820251465, r4)
			r24 = fma(r12, 6.2831854820251465, r18)
			r12 = fma(r21, K[48], r13)
			r13 = fma(r21, K[46], r16)
			r16 = fma(r21, K[37], r9)
			r9 = fma(r10, r15, r8)
			r10 = fma(r28, r15, r19)
			r19 = fma(r20, r15, r24)
			r20 = fma(r5, K[24], r12)
			r12 = fma(r5, K[44], r16)
			r16 = fma(r5, K[25], r13)
			r13 = ((-0.28630419774073745) * r25)
			r25 = exp2(r13)
			r13 = fma(r25, (-5.5555553347976208), 5.5555553347976208)
			K[27] = (r14 * D[3][2])
			K[26] = (r17 * D[3][3])
			r17 = cos(r19)
			K[36] = (r26 * D[3][4])
			r26 = cos(r10)
			r14 = sin(r10)
			r10 = fma(r13, K[45], r12)
			r12 = cos(r9)
			r25 = fma(r13, K[39], r20)
			r20 = fma(r13, K[47], r16)
			r16 = (K[5] * (-0.28630419774073745))
			r13 = exp2(r16)
			r16 = fma((-5.0390285276446809), r13, 5.0390285276446809)
			r13 = (0.0 - r16)
			r16 = (K[5] + r13)
			r13 = (r16 * 5.5555553347976208)
			r16 = (r13 * 0.00050000002374872565)
			r13 = (r16 * 0)
			r5 = (r16 * (-1))
			r15 = (r16 * 0)
			r16 = (r5 * K[12])
			r24 = sin(r9)
			r9 = (r5 * K[38])
			K[10] = sin(r19)
			r19 = (r5 * K[9])
			r5 = fma(r25, r1, r7)
			r7 = (r14 * r12)
			r28 = fma(r10, r1, r22)
			r22 = fma(r13, K[48], r16)
			r16 = fma(r13, K[46], r9)
			r9 = fma(r13, K[37], r19)
			r19 = fma(r20, r1, r3)
			K[22] = (r17 * r12)
			r1 = (r26 * r12)
			r12 = fma(r15, K[24], r22)
			r22 = (r26 * r24)
			K[56] = (r17 * r26)
			r26 = (r14 * r24)
			r3 = fma(r15, K[44], r9)
			r9 = fma(r15, K[25], r16)
			K[29] = (r17 * r14)
			r14 = (0.0 - r22)
			K[50] = fma(K[10], r7, r14)
			r14 = (0.0 - r7)
			K[32] = fma(K[10], r22, r14)
			K[33] = (0.0 - K[10])
			K[31] = (r17 * r24)
			r17 = (r28 * K[21])
			r24 = (r28 * K[23])
			r22 = (r28 * K[49])
			K[35] = fma(K[10], r1, r26)
			K[40] = fma(K[10], r26, r1)
			r1 = fma(r5, K[15], r17)
			r17 = A.EmtMat0Attr[4]
			r26 = fma(r5, K[14], r24)
			r24 = fma(r5, K[18], r22)
			r5 = A.EmtMat1Attr[4]
			r22 = A.EmtMat2Attr[4]
			r28 = fma(r19, K[16], r24)
			r24 = fma(r19, K[8], r26)
			K[13] = (r28 + r17)
			r17 = fma(r19, K[43], r1)
			K[17] = (r24 + r5)
			K[20] = (r17 + r22)
			r22 = (K[5] < 0.0010000000474974513)
			K[34] = (0.0 - K[13])
			K[28] = (0.0 - K[17])
			r17 = (K[5] * (-0.28630419774073745))
			r5 = exp2(r17)
			r17 = fma(r5, (-5.5555553347976208), 5.5555553347976208)
			r5 = fma(r17, K[45], r3)
			r3 = fma(r17, K[39], r12)
			K[55] = (0.0 - K[20])
			r12 = fma(r17, K[47], r9)
			K[41] = r5
			K[42] = r3
			K[19] = r12
			if r22 then
				r22 = (K[45] * K[45])
				r12 = fma(K[39], K[39], r22)
				r22 = fma(K[47], K[47], r12)
				r12 = rsq(r22)
				r22 = (r12 * K[39])
				r3 = (r12 * K[45])
				r5 = (r12 * K[47])
				r12 = fma(r22, (-0.0010000000474974513), r25)
				r22 = fma(r3, (-0.0010000000474974513), r10)
				r3 = fma(r5, (-0.0010000000474974513), r20)
				K[41] = r22
				K[42] = r12
				K[19] = r3
			end
			r3 = (0.0 - K[41])
			r12 = (r10 + r3)
			r10 = (0.0 - K[42])
			K[52] = (r25 + r10)
			r25 = (0.0 - K[19])
			K[54] = (r20 + r25)
			r25 = (r12 * K[21])
			r20 = (r12 * K[23])
			r10 = (r12 * K[49])
			r12 = fma(K[52], K[15], r25)
			r25 = fma(K[52], K[14], r20)
			r20 = fma(K[52], K[18], r10)
			r10 = fma(K[54], K[43], r12)
			K[53] = fma(K[54], K[8], r25)
			r25 = fma(K[54], K[16], r20)
			K[30] = (0.0 + r10)
			K[11] = (0.0 + K[53])
			K[51] = (0.0 + r25)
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[26] * r5)
			r5 = (K[27] * r8)
			r8 = (K[36] * r7)
			r7 = nx
			r9 = ny
			r10 = nz
			r11 = (r6 * K[33])
			r12 = fma(r5, K[22], r11)
			r11 = (r6 * K[56])
			r13 = (0.0 * r6)
			r14 = (K[56] * r9)
			r15 = (r6 * K[29])
			r6 = fma(r5, K[35], r11)
			r11 = fma(K[31], r8, r12)
			r12 = (0.0 - r9)
			r9 = (K[10] * r12)
			r12 = fma(K[35], r7, r14)
			r14 = fma(0.0, r5, r13)
			r13 = fma(r5, K[50], r15)
			r15 = fma(K[32], r8, r6)
			r6 = (0.0 + r11)
			r11 = fma(K[22], r7, r9)
			r7 = fma(0.0, r8, r14)
			r14 = fma(K[40], r8, r13)
			r13 = (0.0 + r15)
			r15 = (r6 * K[37])
			r8 = (r6 * K[44])
			r9 = (r6 * K[9])
			r6 = fma(K[31], r10, r11)
			r11 = (0.0 + r14)
			r14 = fma(r13, K[48], r15)
			r15 = fma(r13, K[24], r8)
			r8 = fma(r13, K[12], r9)
			r9 = (r7 + 1.0)
			r7 = fma(r11, K[46], r14)
			r14 = fma(r11, K[25], r15)
			r15 = fma(r11, K[38], r8)
			r8 = fma(K[13], r9, r7)
			r7 = fma(K[32], r10, r12)
			r12 = (r6 * K[37])
			r6 = fma(K[17], r9, r15)
			r15 = (K[34] + r8)
			r10 = fma(K[20], r9, r14)
			r14 = fma(r7, K[48], r12)
			r12 = (K[28] + r6)
			r7 = (r15 * r15)
			r9 = r14
			r14 = r8
			r11 = r6
			r13 = r10
			r5 = fma(r12, r12, r7)
			r7 = (K[55] + r10)
			r16 = fma(r7, r7, r5)
			r5 = sqrt(r16)
			r17 = (r5 > 0.0)
			r5 = K[52]
			r18 = K[54]
			r19 = K[53]
			r20 = K[51]
			r21 = K[11]
			r22 = K[30]
			if r17 then
				r17 = (0.0 < D[2][4])
				if r17 then
					r9 = D[2][4]
				end
				if r17 then
					r23 = (1.0 / r9)
					r5 = r23
				end
				r23 = r5
				if r17 then
					r9 = (K[51] * r5)
					r18 = r9
				end
				r9 = r18
				if r17 then
					r18 = (K[11] * r5)
					r19 = r18
				end
				r18 = r19
				if r17 then
					r19 = (K[30] * r5)
					r23 = r19
				end
				r19 = r23
				if (not r17) then
					r17 = (K[5] + 1.0)
					r23 = ((-0.28630419774073745) * r17)
					r5 = exp2(r23)
					r23 = fma((-5.0390285276446809), r5, 5.0390285276446809)
					r5 = (0.0 - r23)
					r23 = (r17 + r5)
					r5 = (r23 * 5.5555553347976208)
					r23 = (r5 * 0.00050000002374872565)
					r5 = (r23 * 0)
					r24 = (r23 * (-1))
					r25 = (r23 * 0)
					r23 = (r24 * K[9])
					r26 = (r24 * K[12])
					r27 = (r24 * K[38])
					r24 = fma(r5, K[37], r23)
					r23 = fma(r5, K[48], r26)
					r26 = fma(r5, K[46], r27)
					r5 = fma(r25, K[44], r24)
					r24 = ((-0.28630419774073745) * r17)
					r17 = exp2(r24)
					r24 = fma(r17, (-5.5555553347976208), 5.5555553347976208)
					r17 = fma(r25, K[24], r23)
					r23 = fma(r24, K[45], r5)
					r5 = fma(r25, K[25], r26)
					r25 = fma(r24, K[39], r17)
					r17 = (0.0 - K[41])
					r26 = (r23 + r17)
					r23 = fma(r24, K[47], r5)
					r24 = (0.0 - K[42])
					r5 = (r25 + r24)
					r25 = (r26 * K[49])
					r24 = (r26 * K[23])
					r17 = (r26 * K[21])
					r26 = (0.0 - K[19])
					r27 = (r23 + r26)
					r26 = fma(r5, K[18], r25)
					r25 = fma(r5, K[14], r24)
					r24 = fma(r5, K[15], r17)
					r5 = fma(r27, K[16], r26)
					r26 = fma(r27, K[8], r25)
					r25 = fma(r27, K[43], r24)
					r27 = (0.0 + r5)
					r5 = (0.0 + r26)
					r26 = (0.0 + r25)
					r20 = r27
					r21 = r5
					r22 = r26
					r9 = r27
					r18 = r5
					r19 = r26
				end
				r26 = (r20 * r20)
				r5 = rsq(r16)
				r16 = fma(r21, r21, r26)
				r26 = fma(r22, r22, r16)
				r16 = (r15 * r5)
				r15 = sqrt(r26)
				r27 = (r12 * r5)
				r12 = (r7 * r5)
				r5 = (r15 > 0.0)
				if r5 then
					r5 = (r9 * 1.7000000476837158)
					r9 = rsq(r26)
					r26 = (r18 * 1.7000000476837158)
					r18 = (r9 * r20)
					r20 = (r9 * r21)
					r21 = (r16 * r18)
					r16 = (r9 * r22)
					r9 = fma(r27, r20, r21)
					r27 = fma(r12, r16, r9)
					r12 = (r19 * 1.7000000476837158)
					r19 = fma(r27, r5, r8)
					r8 = fma(r27, r26, r6)
					r26 = fma(r27, r12, r10)
					r14 = r19
					r11 = r8
					r13 = r26
				end
			end
			r26 = (r14 * W[2][1])
			r8 = (r14 * W[1][1])
			r19 = (r14 * W[0][1])
			r12 = (r14 * W[3][1])
			r27 = (r14 * W[11][1])
			r10 = (r14 * W[9][1])
			r6 = (r14 * W[8][1])
			r14 = fma(r11, W[0][2], r19)
			r19 = fma(r11, W[11][2], r27)
			r27 = fma(r11, W[9][2], r10)
			r10 = fma(r11, W[8][2], r6)
			r6 = fma(r11, W[3][2], r12)
			r12 = fma(r13, W[9][3], r27)
			r27 = fma(r13, W[8][3], r10)
			r10 = fma(r11, W[2][2], r26)
			r26 = fma(r11, W[1][2], r8)
			r11 = fma(r13, W[0][3], r14)
			r14 = fma(r13, W[2][3], r10)
			r10 = fma(r13, W[1][3], r26)
			r26 = fma(r13, W[3][3], r6)
			r6 = fma(r13, W[11][3], r19)
			r19 = (r11 + W[0][4])
			r11 = (r10 + W[1][4])
			r10 = (r19 * W[6][1])
			r13 = (r19 * W[7][1])
			r19 = (r14 + W[2][4])
			r14 = fma(r11, W[6][2], r10)
			r10 = fma(r11, W[7][2], r13)
			r13 = (r19 + 0.10000000149011612)
			r19 = (r26 + W[3][4])
			r26 = fma(r13, W[7][3], r10)
			r10 = fma(r13, W[6][3], r14)
			r13 = fma(r19, W[7][4], r26)
			r26 = fma(r19, W[6][4], r10)
			r19 = (1.0 / r13)
			r13 = (r26 * r19)
			r19 = (r6 + W[11][4])
			r6 = (r27 + W[8][4])
			r27 = (r12 + W[9][4])
			r12 = (r13 * r19)
			r3 = r6
			r4 = r27
			r1 = r12
			r2 = r19
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

