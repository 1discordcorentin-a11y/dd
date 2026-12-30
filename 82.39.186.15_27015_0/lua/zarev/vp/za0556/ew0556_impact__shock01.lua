-- oink.industries
-- lua source: lua/zarev/vp/za0556/ew0556_impact__shock01.lua
local H = ...
local band = H.band
local clamp = H.clamp
local exp2 = H.exp2
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = (r1 < 0.0010000000474974513)
			r12 = A.EmtMat0Attr[1]
			r13 = A.EmtMat0Attr[2]
			r14 = A.EmtMat0Attr[3]
			r15 = A.EmtMat1Attr[1]
			r16 = A.EmtMat1Attr[2]
			r17 = A.EmtMat1Attr[3]
			r18 = ((-0.074000599547213899) * r7)
			r19 = exp2(r18)
			r18 = fma((-19.495720694526682), r19, 19.495720694526682)
			r19 = (0.0 - r18)
			r18 = (r19 + r7)
			r19 = (r18 * 19.999995231629555)
			r18 = (r19 * 0)
			r19 = (r18 * 0)
			r20 = (r18 * (-1))
			r21 = (r18 * 0)
			r18 = ((-0.074000599547213899) * r7)
			r7 = exp2(r18)
			r18 = fma(r7, (-19.999995231629555), 19.999995231629555)
			r7 = fma(r18, r2, r20)
			r20 = fma(r18, r6, r21)
			r21 = fma(r18, r5, r19)
			r19 = (r1 * (-0.074000599547213899))
			r18 = exp2(r19)
			r19 = fma((-19.495720694526682), r18, 19.495720694526682)
			r18 = (0.0 - r19)
			r19 = (r1 + r18)
			r18 = (r19 * 19.999995231629555)
			r19 = (r18 * 0)
			r18 = (r19 * 0)
			r22 = (r19 * (-1))
			r23 = (r19 * 0)
			r19 = (r1 * (-0.074000599547213899))
			r1 = exp2(r19)
			r19 = fma(r1, (-19.999995231629555), 19.999995231629555)
			r1 = fma(r19, r2, r22)
			r22 = fma(r19, r6, r23)
			r23 = fma(r19, r5, r18)
			r19 = r23
			r23 = r1
			r1 = r22
			if r11 then
				r11 = (r5 * r5)
				r22 = fma(r2, r2, r11)
				r11 = fma(r6, r6, r22)
				r22 = rsq(r11)
				r11 = (r22 * r5)
				r5 = (r22 * r2)
				r2 = (r22 * r6)
				r6 = fma(r11, (-0.0010000000474974513), r21)
				r11 = fma(r5, (-0.0010000000474974513), r7)
				r5 = fma(r2, (-0.0010000000474974513), r20)
				r19 = r6
				r23 = r11
				r1 = r5
			end
			r5 = (0.0 - r19)
			r19 = (r21 + r5)
			r5 = (0.0 - r23)
			r23 = (r7 + r5)
			r5 = (0.0 - r1)
			r1 = (r20 + r5)
			r5 = (r19 * r12)
			r11 = (r19 * r15)
			r6 = fma(r23, r13, r5)
			r5 = (r19 * r8)
			r19 = fma(r23, r16, r11)
			r11 = fma(r1, r14, r6)
			r6 = fma(r23, r9, r5)
			r5 = fma(r1, r17, r19)
			r19 = (0.0 + r11)
			r11 = fma(r1, r10, r6)
			r1 = (0.0 + r5)
			r5 = (r19 * r19)
			r6 = (0.0 + r11)
			r11 = (r3 >= 0)
			r23 = (r11 and 1.0 or 0.0)
			r11 = fma(r1, r1, r5)
			r5 = fma(r6, r6, r11)
			r11 = sqrt(r5)
			r5 = (r11 < 0.0010000000474974513)
			r11 = r19
			r19 = r1
			r1 = r6
			if r5 then
				r5 = (r21 * r8)
				r6 = (r21 * r15)
				r2 = (r21 * r12)
				r22 = fma(r7, r9, r5)
				r5 = fma(r7, r16, r6)
				r6 = fma(r7, r13, r2)
				r2 = fma(r20, r10, r22)
				r22 = fma(r20, r17, r5)
				r5 = fma(r20, r14, r6)
				r6 = (0.0 + r2)
				r2 = (0.0 + r22)
				r22 = (0.0 + r5)
				r11 = r22
				r19 = r2
				r1 = r6
			end
			r6 = (r11 * r11)
			r2 = (r3 >= 0.14000000059604645)
			r22 = (r2 and 1.0 or 0.0)
			r2 = fma(r19, r19, r6)
			r6 = (r3 + 0)
			r5 = fma(r23, (-0.31999999284744263), 0.31999999284744263)
			r18 = fma(r23, (-1.0099999904632568), 1.0099999904632568)
			r24 = (r3 + (-0.14000000059604645))
			r25 = fma(r1, r1, r2)
			r2 = (0.0 - r22)
			r26 = fma(r23, r2, r23)
			r2 = rsq(r25)
			r25 = fma(r6, 4.1428570060097449, 0.31999999284744263)
			r23 = fma(r6, 3.6428570592281773, 1.0099999904632568)
			r6 = fma(2.0624998457497021, r24, 0.89999997615814209)
			r27 = A.ScaleAttr[4]
			r28 = (r3 >= 0.46000000834465027)
			r29 = (r28 and 1.0 or 0.0)
			r28 = fma(0.90624985884642573, r24, 1.5199999809265137)
			r24 = (r3 + (-0.46000000834465027))
			r30 = fma(r25, r26, r5)
			r5 = fma(r23, r26, r18)
			r26 = A.LocalPosAttr[1]
			r18 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r29)
			r31 = fma(r22, r25, r22)
			r22 = fma(0.81481493337000865, r24, 1.559999942779541)
			K[11] = (r2 * r19)
			r19 = A.ScaleAttr[2]
			r25 = fma(0.3518519632528529, r24, 1.809999942779541)
			K[9] = (r2 * r1)
			r1 = (0.0 - r3)
			r24 = fma(r29, r1, r29)
			r29 = fma(r28, r31, r5)
			K[7] = (r2 * r11)
			r2 = (0.0 - W[16][3])
			r11 = (K[11] * r2)
			r2 = fma(r6, r31, r30)
			r31 = (0.0 - W[16][1])
			r30 = (K[9] * r31)
			r31 = fma(r25, r24, r29)
			r25 = (0.0 - W[16][2])
			r29 = (K[7] * r25)
			r25 = (0.0 - W[16][2])
			r6 = (0.0 - r11)
			r11 = fma(K[9], r25, r6)
			r25 = fma(r22, r24, r2)
			r2 = (0.0 - W[16][3])
			r22 = (0.0 - r30)
			r30 = fma(K[7], r2, r22)
			r22 = fma(r3, 2, r31)
			r31 = (r11 * r11)
			r2 = fma(r21, r27, r26)
			r26 = (0.0 - W[16][1])
			r21 = (0.0 - r29)
			r29 = fma(K[11], r26, r21)
			r21 = fma(r3, 2, r25)
			r3 = A.EmtMat0Attr[4]
			r25 = fma(r7, r27, r18)
			r18 = A.EmtMat1Attr[4]
			r7 = fma(r30, r30, r31)
			r31 = (r22 * r19)
			r22 = A.EmtMat2Attr[4]
			r19 = (r2 * r12)
			r12 = (r4 * r21)
			r4 = fma(r29, r29, r7)
			r7 = rsq(r4)
			K[17] = (r31 * D[3][3])
			r31 = fma(r20, r27, r23)
			r23 = fma(r25, r13, r19)
			r13 = (r2 * r15)
			K[12] = (r12 * D[3][2])
			r12 = (r2 * r8)
			r8 = fma(r31, r14, r23)
			r23 = fma(r25, r16, r13)
			K[8] = (r11 * r7)
			r11 = fma(r25, r9, r12)
			r9 = fma(r31, r17, r23)
			K[13] = (r8 + r3)
			K[15] = (r30 * r7)
			r30 = fma(r31, r10, r11)
			K[16] = (r29 * r7)
			K[14] = (r9 + r18)
			K[10] = (r30 + r22)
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
			r3 = 1
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0.89999997615814209, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[17] * r5)
			r5 = (K[12] * r9)
			r9 = (K[7] * r8)
			r7 = (K[11] * r8)
			r6 = fma(r5, K[8], r9)
			r9 = (K[9] * r8)
			r8 = fma(r5, K[15], r7)
			r7 = (r6 + K[13])
			r6 = fma(r5, K[16], r9)
			r9 = (r8 + K[14])
			r8 = (0.0 + r7)
			r7 = (r6 + K[10])
			r6 = (0.0 + r9)
			r9 = (r8 * W[11][1])
			r5 = (r8 * W[10][1])
			r10 = (r8 * W[9][1])
			r11 = (r8 * W[8][1])
			r8 = (0.0 + r7)
			r7 = fma(r6, W[11][2], r9)
			r9 = fma(r6, W[10][2], r5)
			r5 = fma(r6, W[9][2], r10)
			r10 = fma(r6, W[8][2], r11)
			r6 = fma(r8, W[11][3], r7)
			r7 = fma(r8, W[10][3], r9)
			r9 = fma(r8, W[9][3], r5)
			r5 = fma(r8, W[8][3], r10)
			r8 = (r6 + W[11][4])
			r6 = (r7 + W[10][4])
			r7 = (r9 + W[9][4])
			r9 = (r5 + W[8][4])
			r2 = r9
			r4 = r7
			r1 = r6
			r3 = r8
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

